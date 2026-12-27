#!/usr/bin/env python3
"""Claude Code PreToolUse hook: keep Claude away from Bitwarden secret values.

Claude may run programs with secrets via `with-secrets <program> ...`, but may
not run `bws` itself, touch the access token, read process environments, or
run `with-secrets` with a program that isn't on ALLOWED_PROGRAMS (e.g.
`with-secrets env`). Exit code 2 blocks the tool call and shows stderr to
Claude.

This is a guardrail against accidents, not a security boundary: Claude runs as
the same user that owns the token.
"""

import json
import os
import re
import shlex
import sys

# Programs Claude may start through `with-secrets`. Edit freely; the file is
# linked from the dotfiles repo, so changes apply right away.
ALLOWED_PROGRAMS = {
    "npm", "npx", "pnpm", "yarn", "bun",
    "cargo", "go", "uv",
    "docker", "make", "just",
}

# with-secrets options that never print secret values.
ALLOWED_OPTIONS = {"--keys", "--list", "--help", "-h"}

# Raw-text patterns that are blocked in commands and in written file contents.
FORBIDDEN = [
    (re.compile(r"\.config/bws|access-token|BWS_ACCESS_TOKEN"),
     "touches the Bitwarden access token"),
    (re.compile(r"(?<![\w.-])(?:\S*/)?bws(?![\w.-])"),
     "runs the bws CLI directly"),
    (re.compile(r"/environ\b"),
     "reads a process environment from /proc"),
    (re.compile(r"(?<![\w.-])(?:strace|ltrace|gdb|bpftrace)(?![\w.-])"),
     "traces processes, which can expose their environment"),
]

# Files whose written content is not checked (they implement this setup).
CONTENT_EXEMPT = {"guard-secrets.py", "secrets.nix", "CLAUDE.md", "README.md", "settings.json"}

# Words that run the next word as a command (`sudo with-secrets ...`).
PREFIX_WORDS = {"sudo", "env", "exec", "command", "nohup", "time", "nice"}
# Their options that take a separate value (`sudo -u me`, `nice -n 5`).
PREFIX_VALUE_OPTIONS = {
    "-u", "-g", "-C", "-D", "-h", "-p", "-r", "-t", "-U", "-n", "-a",
    "--user", "--group", "--chdir", "--unset", "--adjustment",
}
# Options whose value is itself a command line (`env -S "..."`).
COMMAND_STRING_OPTIONS = {"-c", "-S", "--split-string"}
SHELL_PUNCT = "();<>|&"


def block(reason: str) -> None:
    print(
        f"Blocked by guard-secrets hook: this {reason}. "
        "Secrets from Bitwarden must never be read. Run programs with "
        "`with-secrets <program> ...` (allowed programs: "
        f"{', '.join(sorted(ALLOWED_PROGRAMS))}); list the available env var "
        "names with `with-secrets --keys`.",
        file=sys.stderr,
    )
    sys.exit(2)


def check_text(text: str, what: str) -> None:
    for pattern, reason in FORBIDDEN:
        if pattern.search(text):
            block(f"{what} {reason}")


def tokenize(command: str) -> list[str]:
    """Split a shell command into words and operators (raises ValueError).

    Newlines become `;` so each line starts a new command; inside quotes that
    only changes text, which is harmless here.
    """
    lexer = shlex.shlex(command.replace("\n", ";"), posix=True, punctuation_chars=True)
    lexer.whitespace_split = True
    lexer.commenters = ""
    return list(lexer)


def is_operator(word: str) -> bool:
    return bool(word) and all(c in SHELL_PUNCT for c in word)


def with_secrets_programs(words: list[str]):
    """Yield the program each `with-secrets` in command position would start.

    Quoted text (commit messages, echo arguments) is a single word that is not
    in command position, so prose mentioning with-secrets is fine. Strings
    passed to `sh -c` or `eval` are checked as commands themselves.
    """
    expect_command = True  # at the start of a simple command
    after_prefix = False   # after sudo/env/...: their options are skipped
    skip_next = False      # the word after a redirection is a file name
    for i, word in enumerate(words):
        if is_operator(word):
            if ("<" in word or ">" in word) and "|" not in word and ";" not in word:
                skip_next = True
            else:
                expect_command, after_prefix = True, False
            continue
        if skip_next:
            skip_next = False
            continue
        prev = words[i - 1] if i > 0 else ""
        if prev in COMMAND_STRING_OPTIONS or os.path.basename(prev) == "eval":
            try:
                yield from with_secrets_programs(tokenize(word))
            except ValueError:
                yield "<unparseable>"
        if not expect_command:
            continue
        name = os.path.basename(word.lstrip("`"))
        if name in PREFIX_WORDS:
            after_prefix = True
            continue
        if re.fullmatch(r"\w+=.*", word, re.S) or (after_prefix and word.startswith("-")):
            continue
        if after_prefix and prev in PREFIX_VALUE_OPTIONS:
            continue  # the option's value
        expect_command = False
        if name == "eval" or name != "with-secrets":
            continue
        program = None
        for arg in words[i + 1:]:
            if arg == "--":
                continue
            if not is_operator(arg):
                program = arg.rstrip("`")
            break
        if program is not None:
            yield program


def check_bash(command: str) -> None:
    check_text(command, "command")
    try:
        programs = list(with_secrets_programs(tokenize(command)))
    except ValueError:  # unbalanced quotes: be conservative
        programs = ["<unparseable>"] if "with-secrets" in command else []
    for program in programs:
        if program in ALLOWED_OPTIONS:
            continue
        if program.startswith("-"):
            block(f"command uses with-secrets option {program}, which Claude may not use")
        if os.path.basename(program) not in ALLOWED_PROGRAMS:
            block(f"command runs `{program}` with secrets, and it is not on the allowlist")


def main() -> None:
    event = json.load(sys.stdin)
    tool = event.get("tool_name", "")
    data = event.get("tool_input", {}) or {}

    if tool == "Bash":
        check_bash(data.get("command", ""))
    else:
        # Paths and patterns of Read/Grep/Glob/Edit/Write, and written content.
        for key in ("file_path", "path", "pattern", "notebook_path"):
            if isinstance(data.get(key), str):
                check_text(data[key], f"{tool} path")
        # The files that implement this setup necessarily mention the token.
        if os.path.basename(data.get("file_path", "")) in CONTENT_EXEMPT:
            return
        for key in ("content", "new_string", "new_source"):
            if isinstance(data.get(key), str):
                check_text(data[key], f"{tool} content")
        for edit in data.get("edits", []) or []:
            if isinstance(edit, dict):
                check_text(edit.get("new_string", ""), f"{tool} content")


if __name__ == "__main__":
    main()
