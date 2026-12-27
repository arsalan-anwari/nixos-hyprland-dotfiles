#!/usr/bin/env python3
"""Check the Ember Firefox/Thunderbird theme against the installed apps.

Firefox and Thunderbird sometimes rename the CSS variables, IDs and classes
the theme hooks into. A renamed hook doesn't break anything: that part of
the theme just stops applying. This script finds those spots.

It unpacks each app's built-in UI files (omni.ja), collects every variable
and name they use, and lists each `--variable`, `#id` and `.class` in our
userChrome.css / userContent.css that the app no longer knows about. It also
checks that the pref which turns profile CSS on still exists.

Run it after `nix flake update` + rebuild:   ember-mozilla-check
Exit code: 0 = all hooks found, 1 = something to look at.
"""
import os
import re
import shutil
import subprocess
import sys
import tempfile

THEME = os.path.expanduser(os.environ.get("EMBER_MOZILLA_DIR", "~/.config/ember/mozilla"))
APPS = ["firefox", "thunderbird"]
PREF = "toolkit.legacyUserProfileCustomizations.stylesheets"
PATTERNS = ["*.css", "*.xhtml", "*.html", "*.js", "*.mjs", "*.xml", "*.json"]

VAR_RE = re.compile(r"--[A-Za-z0-9_-]+")
WORD_RE = re.compile(r"[A-Za-z_][A-Za-z0-9_-]*")
ID_RE = re.compile(r"#([A-Za-z_][A-Za-z0-9_-]*)")
CLASS_RE = re.compile(r"(?<![0-9A-Za-z_-])\.([A-Za-z_][A-Za-z0-9_-]*)")
HEX_RE = re.compile(r"^[0-9A-Fa-f]{3,8}$")


def find_omni(app):
    """Return the omni.ja archives of the installed app (via its Nix closure)."""
    exe = shutil.which(app)
    if not exe:
        return None, []
    real = os.path.realpath(exe)
    paths = subprocess.run(["nix-store", "-qR", real], capture_output=True,
                           text=True).stdout.split()
    found = []
    for p in paths:
        if app not in os.path.basename(p):
            continue
        lib = os.path.join(p, "lib")
        if not os.path.isdir(lib):
            continue
        for sub in os.listdir(lib):
            for rel in ("omni.ja", "browser/omni.ja"):
                f = os.path.join(lib, sub, rel)
                if os.path.isfile(f):
                    found.append(f)
        if found:
            return p, found
    return None, []


def known_names(archives, tmp):
    """Every --variable and identifier-like word in the app's UI files."""
    variables, words, prefs_text = set(), set(), ""
    for i, ja in enumerate(archives):
        out = os.path.join(tmp, str(i))
        # Mozilla's optimised zip layout makes unzip warn; the files still come out.
        subprocess.run(["unzip", "-qqo", ja, *PATTERNS, "-d", out],
                       stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        for root, _, files in os.walk(out):
            for name in files:
                try:
                    with open(os.path.join(root, name), encoding="utf-8",
                              errors="ignore") as fh:
                        text = fh.read()
                except OSError:
                    continue
                variables.update(VAR_RE.findall(text))
                words.update(WORD_RE.findall(text))
                if name == "greprefs.js":
                    prefs_text += text
    return variables, words, prefs_text


def strip_css(text):
    """Blank out comments, strings and url(...) but keep line numbers."""
    def blank(m):
        return re.sub(r"[^\n]", " ", m.group(0))
    text = re.sub(r"/\*.*?\*/", blank, text, flags=re.S)
    text = re.sub(r"@import[^;]*;", blank, text)
    text = re.sub(r"url(-prefix)?\([^)]*\)", blank, text)
    text = re.sub(r"\"[^\"\n]*\"|'[^'\n]*'", blank, text)
    return text


def our_hooks(path):
    """(kind, name, line) for every variable, id and class the file relies on."""
    with open(path, encoding="utf-8") as fh:
        lines = strip_css(fh.read()).split("\n")
    seen = set()
    for n, line in enumerate(lines, 1):
        for v in VAR_RE.findall(line):
            if not v.startswith("--ember-"):
                seen.add(("var", v, n))
        for i in ID_RE.findall(line):
            if not HEX_RE.match(i):
                seen.add(("id", i, n))
        for c in CLASS_RE.findall(line):
            seen.add(("class", c, n))
    return seen


def check(app):
    chrome = os.path.join(THEME, app, "chrome")
    files = [os.path.join(chrome, f) for f in ("userChrome.css", "userContent.css")
             if os.path.isfile(os.path.join(chrome, f))]
    pkg, archives = find_omni(app)
    print(f"== {app}: {os.path.basename(pkg) if pkg else 'not installed'}")
    if not archives:
        print("   skipped (app not found)")
        return 0
    with tempfile.TemporaryDirectory(prefix="ember-moz-") as tmp:
        variables, words, prefs = known_names(archives, tmp)

    problems = 0
    if PREF not in prefs:
        print(f"   !! pref {PREF} is gone: profile CSS may no longer load at all")
        problems += 1

    for f in files:
        missing = {}
        for kind, name, line in our_hooks(f):
            ok = name in variables if kind == "var" else name in words
            if not ok:
                missing.setdefault((kind, name), []).append(line)
        rel = os.path.relpath(f, THEME)
        if not missing:
            print(f"   ok  {rel}")
            continue
        print(f"   {len(missing)} unknown in {rel}:")
        for (kind, name), lns in sorted(missing.items(), key=lambda x: min(x[1])):
            shown = name if kind == "var" else ("#" if kind == "id" else ".") + name
            print(f"      line {','.join(map(str, sorted(lns)))}: {shown}")
        problems += len(missing)
    return problems


def main():
    if not shutil.which("unzip"):
        sys.exit("ember-mozilla-check: needs unzip on PATH")
    total = sum(check(app) for app in APPS)
    if total:
        print(f"\n{total} hook(s) to look at. They don't break anything, that bit"
              "\nof the theme just doesn't apply. Find the new name in the app's"
              "\nCSS and update the file, then restart the app.")
        return 1
    print("\nAll theme hooks exist in the installed apps.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
