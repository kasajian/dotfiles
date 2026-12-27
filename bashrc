# ============================================================
# Shared bashrc — sourced by platform-specific rc files
# Works on: macOS, Linux, WSL (Ubuntu), Termux
# ============================================================

# --- Shell Options & History ---
export HISTSIZE=32768
export HISTFILESIZE="${HISTSIZE}"
export SAVEHIST="${HISTSIZE}"

if [ -n "$BASH_VERSION" ]; then
    shopt -s histappend              # Append to history, don't overwrite
    shopt -s checkwinsize            # Update LINES/COLUMNS after each command
    shopt -s cdspell                 # Auto-correct minor typos in cd
    shopt -s globstar 2>/dev/null    # Enable ** recursive globbing (bash 4+)
    export HISTCONTROL='ignoreboth'  # Ignore duplicates and lines starting with space
    export HISTTIMEFORMAT='%Y-%m-%d %H:%M:%S  '
elif [ -n "$ZSH_VERSION" ]; then
    setopt APPEND_HISTORY
    setopt INC_APPEND_HISTORY
    setopt HIST_IGNORE_DUPS
    setopt HIST_IGNORE_SPACE
    setopt EXTENDED_HISTORY
fi

# --- Editor ---
export EDITOR='vim'
export VISUAL='vim'

# --- PATH ---
# Prepend to PATH if not already present
add_to_path_front() {
    case ":$PATH:" in
        *":$1:"*) ;;
        *) export PATH="$1:$PATH" ;;
    esac
}

add_to_path_front "$HOME/.local/bin"
add_to_path_front "$HOME/bin"


# --- Fix Ctrl-S (XON/XOFF flow control) ---
stty -ixon 2>/dev/null

# --- History Search with Arrow Keys ---
if [ -n "$BASH_VERSION" ]; then
    bind '"\e[A": history-search-backward' 2>/dev/null
    bind '"\e[B": history-search-forward'  2>/dev/null
    bind '"\eOA": history-search-backward' 2>/dev/null
    bind '"\eOB": history-search-forward'  2>/dev/null
elif [ -n "$ZSH_VERSION" ]; then
    bindkey '^[[A' history-beginning-search-backward 2>/dev/null
    bindkey '^[[B' history-beginning-search-forward  2>/dev/null
    bindkey '^[OA' history-beginning-search-backward 2>/dev/null
    bindkey '^[OB' history-beginning-search-forward  2>/dev/null
fi

# --- Language / Locale ---
if command -v locale >/dev/null 2>&1 && ! locale -a 2>/dev/null | grep -qi '^en_US\.utf-\?8$'; then
    export LANG='C.UTF-8'
    export LC_ALL='C.UTF-8'
else
    export LANG='en_US.UTF-8'
    export LC_ALL='en_US.UTF-8'
fi

# --- Color Support ---
if [ -x /usr/bin/dircolors ] || [ -x /bin/dircolors ]; then
    eval "$(dircolors -b)"
fi
export CLICOLOR=1
export LS_COLORS='di=34:ln=35:so=32:pi=33:ex=31:bd=34;46:cd=34;43:su=30;41:sg=30;46:tw=30;42:ow=30;43'

# --- ls Aliases (universal) ---
if command ls --color=auto /dev/null >/dev/null 2>&1; then
    alias ls='ls --color=auto'
else
    alias ls='ls -G'
fi
alias ll='ls -alF'
alias la='ls -A'
alias l='ls -CF'
alias ..='cd ..'
alias ...='cd ../..'

# --- grep Aliases ---
alias grep='grep --color=auto'
alias fgrep='fgrep --color=auto'
alias egrep='egrep --color=auto'

# --- Less Colors ---
export LESS='-R'
export LESS_TERMCAP_mb=$'\e[1;31m'
export LESS_TERMCAP_md=$'\e[1;33m'
export LESS_TERMCAP_me=$'\e[0m'
export LESS_TERMCAP_se=$'\e[0m'
export LESS_TERMCAP_so=$'\e[1;44;33m'
export LESS_TERMCAP_ue=$'\e[0m'
export LESS_TERMCAP_us=$'\e[1;32m'

# --- Node.js ---
export NODE_REPL_HISTORY_FILE="$HOME/.node_history"
export NODE_REPL_HISTORY_SIZE='32768'

# --- NVM (Node Version Manager) ---
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"

# --- Git Completion ---
if [ -n "$BASH_VERSION" ]; then
    # Usually auto-loaded by bash-completion; this is a fallback
    if ! type -t __git_complete &>/dev/null; then
        for f in /usr/share/bash-completion/completions/git \
                 /opt/homebrew/etc/bash_completion.d/git-completion.bash \
                 /usr/local/etc/bash_completion.d/git-completion.bash \
                 /etc/bash_completion.d/git-completion.bash; do
            [ -f "$f" ] && { . "$f"; break; }
        done
    fi
elif [ -n "$ZSH_VERSION" ]; then
    if ! command -v compdef >/dev/null 2>&1; then
        autoload -Uz compinit && compinit -u 2>/dev/null
    fi
fi

# --- fzf (Fuzzy Finder) ---
# Ctrl+R: fuzzy history   Ctrl+T: fuzzy file finder   Alt+C: fuzzy cd
# **<TAB>: fuzzy path completion
if [ -n "$BASH_VERSION" ]; then
    if [ -f ~/.fzf.bash ]; then
        . ~/.fzf.bash
    elif [ -f /opt/homebrew/opt/fzf/shell/key-bindings.bash ]; then
        . /opt/homebrew/opt/fzf/shell/key-bindings.bash
        [ -f /opt/homebrew/opt/fzf/shell/completion.bash ] && . /opt/homebrew/opt/fzf/shell/completion.bash
    elif [ -f /usr/local/opt/fzf/shell/key-bindings.bash ]; then
        . /usr/local/opt/fzf/shell/key-bindings.bash
        [ -f /usr/local/opt/fzf/shell/completion.bash ] && . /usr/local/opt/fzf/shell/completion.bash
    fi
elif [ -n "$ZSH_VERSION" ]; then
    if [ -f ~/.fzf.zsh ]; then
        . ~/.fzf.zsh
    elif [ -f /opt/homebrew/opt/fzf/shell/key-bindings.zsh ]; then
        . /opt/homebrew/opt/fzf/shell/key-bindings.zsh
        [ -f /opt/homebrew/opt/fzf/shell/completion.zsh ] && . /opt/homebrew/opt/fzf/shell/completion.zsh
    elif [ -f /usr/local/opt/fzf/shell/key-bindings.zsh ]; then
        . /usr/local/opt/fzf/shell/key-bindings.zsh
        [ -f /usr/local/opt/fzf/shell/completion.zsh ] && . /usr/local/opt/fzf/shell/completion.zsh
    fi
fi

# --- Source private/local overrides (secrets, machine-specific) ---
if [ -f ~/.bash_private ]; then
    . ~/.bash_private
fi
