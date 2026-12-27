import json
import re
import subprocess
import sys
import tomllib
from pathlib import Path

import gi

gi.require_version("Gtk", "4.0")
gi.require_version("Gdk", "4.0")
from gi.repository import Gdk, Gtk

HERE = Path(__file__).resolve().parent

MODS = [(64, "Super"), (4, "Ctrl"), (8, "Alt"), (1, "Shift")]
KEYS = {
    "mouse:272": "Left drag", "mouse:273": "Right drag",
    "mouse_down": "Scroll down", "mouse_up": "Scroll up",
    "slash": "/", "RETURN": "Enter", "SPACE": "Space", "ESCAPE": "Esc",
    "left": "Left", "right": "Right", "up": "Up", "down": "Down",
}
# hyprctl doesn't list gestures.
EXTRA = [("Default", "Workspaces", "3-finger swipe", "Previous / next workspace")]

CSS = """
.ember-tabs { padding: 10px 12px 0 12px; }
.ember-search { margin: 10px 12px; }
.ember-group { color: @ember_faint; font-size: 0.8em; font-weight: bold;
             letter-spacing: 1px; margin: 14px 0 4px 0; }
.ember-key { color: @ember_accent; font-family: "JetBrainsMono Nerd Font", monospace; }
.ember-desc { color: @ember_fg; }
.ember-row { padding: 3px 0; }
.ember-count { color: @ember_faint; font-family: "JetBrainsMono Nerd Font", monospace; }
.ember-about { color: @ember_muted; margin: 0 0 4px 22px; }
.ember-appname { color: @ember_bright; font-weight: bold;
                                     letter-spacing: 1px; }
.ember-app { border-bottom: 1px solid @ember_border; }
.ember-empty { color: @ember_faint; margin: 24px; }
"""


def hypr_binds():
    try:
        out = subprocess.run(["hyprctl", "binds", "-j"], capture_output=True,
                             text=True, check=True).stdout
        binds = json.loads(out)
    except (OSError, subprocess.CalledProcessError, json.JSONDecodeError):
        return []
    rows, seen = [], set()
    for b in binds:
        if not b.get("has_description"):
            continue
        parts = b["description"].split("/", 2)
        tab, group, desc = parts if len(parts) == 3 else ("Custom", "Other", parts[-1])
        mods = [name for bit, name in MODS if b["modmask"] & bit]
        key = KEYS.get(b["key"], re.sub(r"^XF86", "", b["key"]))
        row = (tab, group, " + ".join(mods + [key]), desc)
        if row not in seen:
            seen.add(row)
            rows.append(row)
    return merge_numbered(rows + EXTRA)


def merge_numbered(rows):
    out, slots = [], {}
    for tab, group, key, desc in rows:
        k, d = re.search(r"\d+$", key), re.search(r"\d+$", desc)
        if not (k and d and k.group() == d.group()):
            out.append((tab, group, key, desc))
            continue
        tmpl = (tab, group, key[:k.start()], desc[:d.start()])
        if tmpl not in slots:
            slots[tmpl] = len(out)
            out.append((tmpl, []))
        out[slots[tmpl]][1].append(int(k.group()))
    merged = []
    for row in out:
        if isinstance(row[0], tuple):
            (tab, group, key, desc), nums = row
            n = f"{min(nums)}..{max(nums)}" if len(nums) > 1 else str(nums[0])
            row = (tab, group, key + n, desc + n)
        merged.append(row)
    return merged


def load_apps():
    apps = []
    for f in sorted((HERE / "apps").glob("*.toml")):
        try:
            data = tomllib.loads(f.read_text())
        except tomllib.TOMLDecodeError as e:
            print(f"{f.name}: {e}", file=sys.stderr)
            continue
        apps.append(data)
    return sorted(apps, key=lambda a: a.get("name", "").lower())


def label(text, *classes, xalign=0.0, **kw):
    w = Gtk.Label(label=text, xalign=xalign, **kw)
    for c in classes:
        w.add_css_class(c)
    return w


class Row(Gtk.Box):
    def __init__(self, key, desc, extra=""):
        super().__init__(spacing=16)
        self.add_css_class("ember-row")
        self.text = f"{key} {desc} {extra}".lower()
        k = label(key, "ember-key", width_chars=26, max_width_chars=26)
        k.set_ellipsize(3)
        self.append(k)
        d = label(desc, "ember-desc", hexpand=True, wrap=True)
        self.append(d)


class Group(Gtk.Box):
    def __init__(self, title, rows, extra=""):
        super().__init__(orientation=Gtk.Orientation.VERTICAL)
        self.append(label(title.upper(), "ember-group"))
        self.rows = [Row(k, d, f"{title} {extra}") for k, d in rows]
        for r in self.rows:
            self.append(r)

    def filter(self, q):
        hits = 0
        for r in self.rows:
            r.set_visible(q in r.text)
            hits += r.get_visible()
        self.set_visible(hits > 0)
        return hits


def scrolled(child):
    child.set_margin_start(16)
    child.set_margin_end(16)
    child.set_margin_bottom(16)
    s = Gtk.ScrolledWindow(vexpand=True, hscrollbar_policy=Gtk.PolicyType.NEVER)
    s.set_child(child)
    return s


class BindsPage(Gtk.Box):
    def __init__(self, rows):
        super().__init__(orientation=Gtk.Orientation.VERTICAL)
        groups = {}
        for group, key, desc in rows:
            groups.setdefault(group, []).append((key, desc))
        self.groups = [Group(g, r) for g, r in groups.items()]
        for g in self.groups:
            self.append(g)
        self.empty = label("No matches", "ember-empty", xalign=0.5, visible=False)
        self.append(self.empty)
        if not self.groups:
            self.empty.set_label("No binds found (is Hyprland running?)")
            self.empty.set_visible(True)

    def filter(self, q):
        hits = sum(g.filter(q) for g in self.groups)
        self.empty.set_visible(hits == 0)


class AppSection(Gtk.Expander):
    def __init__(self, app):
        super().__init__()
        self.add_css_class("ember-app")
        name = app.get("name", "?")
        sections = app.get("section", [])
        total = sum(len(s.get("keys", [])) for s in sections)
        head = Gtk.Box(spacing=12, margin_top=8, margin_bottom=8)
        head.append(label(name.upper(), "ember-appname", hexpand=True))
        self.count = label(f"{total} keys", "ember-count")
        head.append(self.count)
        self.set_label_widget(head)

        body = Gtk.Box(orientation=Gtk.Orientation.VERTICAL)
        body.set_margin_start(4)
        body.set_margin_bottom(10)
        if app.get("about"):
            body.append(label(app["about"], "ember-about", wrap=True))
        self.groups = [Group(s.get("title", ""), s.get("keys", []), name) for s in sections]
        for g in self.groups:
            body.append(g)
        self.set_child(body)
        self.name = name.lower()
        self.total = total

    def filter(self, q):
        if q and q in self.name:
            q = ""
        hits = sum(g.filter(q) for g in self.groups)
        self.set_visible(hits > 0)
        self.count.set_label(f"{hits} / {self.total} keys" if hits != self.total else f"{self.total} keys")
        return hits


class AppsPage(Gtk.Box):
    def __init__(self, apps):
        super().__init__(orientation=Gtk.Orientation.VERTICAL)
        self.apps = [AppSection(a) for a in apps]
        for a in self.apps:
            self.append(a)
        self.empty = label("No matches", "ember-empty", xalign=0.5, visible=not self.apps)
        if not self.apps:
            self.empty.set_label("No apps yet: add a file to ~/.config/ember/shortcuts/apps")
        self.append(self.empty)

    def filter(self, q):
        hits = 0
        for a in self.apps:
            n = a.filter(q)
            hits += n
            if q:
                a.set_expanded(n > 0)
        if not q:
            for a in self.apps:
                a.set_expanded(False)
        self.empty.set_visible(hits == 0)


class Window(Gtk.ApplicationWindow):
    def __init__(self, app):
        super().__init__(application=app, title="Shortcuts")
        self.set_default_size(760, 640)

        rows = hypr_binds()
        self.pages = {
            "default": BindsPage([r[1:] for r in rows if r[0] == "Default"]),
            "custom": BindsPage([r[1:] for r in rows if r[0] != "Default"]),
            "apps": AppsPage(load_apps()),
        }
        self.stack = Gtk.Stack(transition_type=Gtk.StackTransitionType.NONE)
        for name, page in self.pages.items():
            self.stack.add_titled(scrolled(page), name, name.upper())
        self.stack.connect("notify::visible-child-name", lambda *_: self.refilter())

        tabs = Gtk.StackSwitcher(stack=self.stack)
        tabs.add_css_class("ember-tabs")
        self.search = Gtk.SearchEntry(placeholder_text="Search…")
        self.search.add_css_class("ember-search")
        self.search.connect("search-changed", lambda *_: self.refilter())

        box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL)
        box.append(tabs)
        box.append(self.search)
        box.append(self.stack)
        self.set_child(box)
        self.search.set_key_capture_widget(self)

        keys = Gtk.EventControllerKey()
        keys.connect("key-pressed", self.on_key)
        self.add_controller(keys)
        self.search.grab_focus()

    def refilter(self):
        q = self.search.get_text().strip().lower()
        self.pages[self.stack.get_visible_child_name()].filter(q)

    def on_key(self, _ctrl, keyval, _code, state):
        ctrl = state & Gdk.ModifierType.CONTROL_MASK
        if keyval in (Gdk.KEY_Tab, Gdk.KEY_ISO_Left_Tab) and ctrl or keyval in (Gdk.KEY_Page_Down, Gdk.KEY_Page_Up) and ctrl:
            names = list(self.pages)
            i = names.index(self.stack.get_visible_child_name())
            back = keyval in (Gdk.KEY_ISO_Left_Tab, Gdk.KEY_Page_Up)
            self.stack.set_visible_child_name(names[(i + (-1 if back else 1)) % len(names)])
            return True
        if ctrl and Gdk.KEY_1 <= keyval <= Gdk.KEY_3:
            self.stack.set_visible_child_name(list(self.pages)[keyval - Gdk.KEY_1])
            return True
        return False


def main():
    app = Gtk.Application(application_id="ember.Shortcuts")

    def activate(a):
        css = Gtk.CssProvider()
        css.load_from_string(f'@import url("file://{Path.home() / ".config/ember"}/colors.css");' + CSS)
        Gtk.StyleContext.add_provider_for_display(
            Gdk.Display.get_default(), css, Gtk.STYLE_PROVIDER_PRIORITY_USER + 1)
        Window(a).present()

    app.connect("activate", activate)
    app.run([])


if __name__ == "__main__":
    main()
