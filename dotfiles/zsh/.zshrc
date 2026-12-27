# zsh, Ember theme (palette: ../ember/README.md).
# Completion, autosuggestions and syntax highlighting are switched on in
# modules/nixos/programs/shell.nix; this file sets options, keys and colours.

# ---- history ---------------------------------------------------------------
HISTFILE=${XDG_STATE_HOME:-$HOME/.local/state}/zsh/history
[[ -d ${HISTFILE:h} ]] || mkdir -p ${HISTFILE:h}
HISTSIZE=50000
SAVEHIST=50000
setopt share_history hist_ignore_all_dups hist_ignore_space hist_reduce_blanks
setopt extended_history

# ---- behaviour -------------------------------------------------------------
setopt auto_cd auto_pushd pushd_ignore_dups interactive_comments
setopt no_beep no_flow_control
WORDCHARS=${WORDCHARS//[\/.-]/}   # Ctrl+W / Alt+B stop at / . -

# ---- keys (emacs style, plus the usual PC keys) ----------------------------
bindkey -e
bindkey '^[[H'    beginning-of-line      # Home
bindkey '^[[F'    end-of-line            # End
bindkey '^[[3~'   delete-char            # Delete
bindkey '^[[1;5D' backward-word          # Ctrl+Left
bindkey '^[[1;5C' forward-word           # Ctrl+Right
bindkey '^H'      backward-kill-word     # Ctrl+Backspace
bindkey '^[[3;5~' kill-word              # Ctrl+Delete
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
bindkey '^[[A' up-line-or-beginning-search     # Up: history matching what's typed
bindkey '^[[B' down-line-or-beginning-search   # Down
bindkey '^[[Z' reverse-menu-complete           # Shift+Tab

# ---- completion ------------------------------------------------------------
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}' 'r:|[._-]=* r:|=*'
zstyle ':completion:*' group-name ''
zstyle ':completion:*:descriptions' format '%F{#6f6e6e}%B%d%b%f'
zstyle ':completion:*:messages'     format '%F{#989898}%d%f'
zstyle ':completion:*:warnings'     format '%F{#c25b56}no matches%f'
zstyle ':completion:*' cache-path ${XDG_CACHE_HOME:-$HOME/.cache}/zsh/compcache
zstyle ':completion:*' use-cache on

# ---- aliases ---------------------------------------------------------------
alias ls='ls --color=auto --group-directories-first'
alias ll='ls -lh'
alias la='ls -lhA'
alias grep='grep --color=auto'
alias diff='diff --color=auto'
alias ip='ip -color=auto'

# ---- colours ---------------------------------------------------------------
# GNU ls / completion: directories in the accent, links rose, executables green.
export LS_COLORS='di=38;2;210;181;171:ln=38;2;180;138;137:ex=38;2;143;169;138:so=38;2;201;162;107:pi=38;2;201;162;107:bd=38;2;201;162;107:cd=38;2;201;162;107:or=38;2;194;91;86:mi=38;2;194;91;86:fi=0'
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS} 'ma=48;2;28;24;23;38;2;248;248;248;1'

# Autosuggestions: the rest of the line in faint.
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#6f6e6e'

# Syntax highlighting: commands in plain text, errors red, strings green,
# paths underlined, options muted, the accent for builtins and keywords.
typeset -gA ZSH_HIGHLIGHT_STYLES
ZSH_HIGHLIGHT_STYLES=(
  default                       'none'
  unknown-token                 'fg=#c25b56'
  reserved-word                 'fg=#d2b5ab'
  alias                         'fg=#e7e7e7'
  suffix-alias                  'fg=#e7e7e7'
  global-alias                  'fg=#d2b5ab'
  builtin                       'fg=#d2b5ab'
  function                      'fg=#e7e7e7'
  command                       'fg=#e7e7e7'
  precommand                    'fg=#d2b5ab,italic'
  commandseparator              'fg=#8f6f6e'
  hashed-command                'fg=#e7e7e7'
  autodirectory                 'fg=#d2b5ab,underline'
  path                          'underline'
  path_pathseparator            'fg=#989898,underline'
  path_prefix                   'underline'
  globbing                      'fg=#c9a26b'
  history-expansion             'fg=#c9a26b'
  single-hyphen-option          'fg=#989898'
  double-hyphen-option          'fg=#989898'
  back-quoted-argument          'fg=#b48a89'
  back-quoted-argument-delimiter 'fg=#8f6f6e'
  single-quoted-argument        'fg=#8fa98a'
  double-quoted-argument        'fg=#8fa98a'
  dollar-quoted-argument        'fg=#8fa98a'
  rc-quote                      'fg=#8fa98a'
  dollar-double-quoted-argument 'fg=#c9a26b'
  back-double-quoted-argument   'fg=#c9a26b'
  back-dollar-quoted-argument   'fg=#c9a26b'
  assign                        'fg=#e7e7e7'
  redirection                   'fg=#8f6f6e'
  comment                       'fg=#6f6e6e,italic'
  named-fd                      'fg=#e7e7e7'
  numeric-fd                    'fg=#e7e7e7'
  arg0                          'fg=#e7e7e7'
)

# ---- prompt ----------------------------------------------------------------
#   ~/Workspace/repo  main*
#   ›
# Directory in the accent, git branch muted (* = uncommitted changes),
# the arrow turns red after a failed command. Duration shows past 5 s.
autoload -Uz vcs_info add-zsh-hook
zstyle ':vcs_info:*' enable git
zstyle ':vcs_info:git:*' check-for-changes true
zstyle ':vcs_info:git:*' unstagedstr '*'
zstyle ':vcs_info:git:*' stagedstr '+'
zstyle ':vcs_info:git:*' formats       ' %F{#989898}%b%F{#c9a26b}%u%c%f'
zstyle ':vcs_info:git:*' actionformats ' %F{#989898}%b%f %F{#c25b56}%a%F{#c9a26b}%u%c%f'

zmodload zsh/datetime
_ember_preexec() { _ember_start=$EPOCHREALTIME }
_ember_precmd() {
  vcs_info
  _ember_took=
  if [[ -n $_ember_start ]]; then
    local s=$(( EPOCHREALTIME - _ember_start ))
    (( s >= 5 )) && _ember_took=" %F{#6f6e6e}$(printf '%.0fs' $s)%f"
    unset _ember_start
  fi
  print -Pn "\e]0;%~\a"   # window title
}
add-zsh-hook preexec _ember_preexec
add-zsh-hook precmd  _ember_precmd

setopt prompt_subst
_ember_host=
[[ -n $SSH_CONNECTION ]] && _ember_host='%F{#6f6e6e}%n@%m%f '
PROMPT=$'\n'"${_ember_host}"'%F{#d2b5ab}%B%~%b%f${vcs_info_msg_0_}${_ember_took}'$'\n''%(?.%F{#d2b5ab}.%F{#c25b56})›%f '
PROMPT2='%F{#6f6e6e}·%f '
RPROMPT='%(?..%F{#c25b56}%?%f)'

# Local, untracked additions.
[[ -r $ZDOTDIR/local.zsh ]] && source $ZDOTDIR/local.zsh
