# Fast command-line tools, used by hand and by Claude Code (see
# dotfiles/claude/CLAUDE.md). ripgrep, jq and gh come from elsewhere.
{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    fd          # find files (respects .gitignore)
    ast-grep    # search and rewrite code by syntax tree
    yq-go       # jq for YAML, TOML and XML
    sd          # find and replace
    fzf         # fuzzy finder
    bat         # cat with syntax highlighting
    eza         # ls with git status
    difftastic  # syntax-aware diff (difft)
    delta       # pager for git diffs
    tokei       # lines of code per language
    hyperfine   # benchmark commands
    watchexec   # rerun a command when files change
    just        # command runner (justfile)
    duckdb      # SQL over CSV, Parquet and JSON files
    xh          # HTTP requests
  ];
}
