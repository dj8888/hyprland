# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.config/zsh//.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# Set the directory we want to store zinit and plugins
ZINIT_HOME="${XDG_DATA_HOME:-${HOME}/.local/share}/zinit/zinit.git"

# Download Zinit, if it's not there yet
if [ ! -d "$ZINIT_HOME" ]; then
   mkdir -p "$(dirname $ZINIT_HOME)"
   git clone https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME"
fi

# Source/Load zinit
source "${ZINIT_HOME}/zinit.zsh"

# Add in Powerlevel10k
zinit ice depth=1; zinit light romkatv/powerlevel10k
# To customize prompt, run `p10k configure` or edit ~/.config/zsh/.p10k.zsh.
[[ ! -f ~/.config/zsh/.p10k.zsh ]] || source ~/.config/zsh/.p10k.zsh

# Add in zsh plugins
zinit light zsh-users/zsh-syntax-highlighting
zinit light zsh-users/zsh-completions
zinit light zsh-users/zsh-autosuggestions
zinit light Aloxaf/fzf-tab

# Add in snippets
zinit snippet OMZL::git.zsh
zinit snippet OMZP::git
zinit snippet OMZP::sudo
zinit snippet OMZP::archlinux
zinit snippet OMZP::command-not-found

# Load completions
autoload -Uz compinit && compinit
zinit cdreplay -q

# vi mode
bindkey -v
export KEYTIMEOUT=1
bindkey '^p' history-search-backward
bindkey '^n' history-search-forward

#History
HISTSIZE=10000
SAVEHIST=$HISTSIZE
HISTFILE="$HOME/.config/zsh/.zsh_history"
HISTDUP=erase
setopt appendhistory
setopt sharehistory
setopt histignorespace
setopt hist_ignore_all_dups
setopt hist_ignore_dups
setopt hist_save_no_dups
setopt hist_find_no_dups

# Completion styling
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' menu no
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'ls --color $realpath'
#zstyle ':fzf-tab:complete:__zoxide_z:*' fzf-preview 'ls --color $realpath'

#Source zprofile
source "${ZDOTDIR}/.zprofile"

# Claude Code profile switching (work vs personal based on cwd)
source "${ZDOTDIR}/claude-profiles.zsh"

#y shell wrapper that provides the ability to change the current working directory when exiting Yazi.
function y() {
	local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
	yazi "$@" --cwd-file="$tmp"
	if cwd="$(command cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
		builtin cd -- "$cwd"
	fi
	rm -f -- "$tmp"
}

#fzf shell integration
eval "$(fzf --zsh)"

#Convinence Aliases:
alias v='nvim'
alias p='sudo pacman'
alias ls="lsd"  #lsd
alias ll="lsd -la"  #lsd
alias cat='bat'
alias fzf="fzf --preview='bat --color=always {}'"
alias gdu='gdu -c' #use terminal colors
# alias pq='pacman -Q | fzf --no-preview --query="$1" | cut -d" " -f 1 | xargs -r pacman -Qi'
pq() {
    pacman -Q | fzf --no-preview --query="${1:-}" | cut -d" " -f 1 | xargs -r pacman -Qi
}
# alias pqe='pacman -Qe | fzf --no-preview | cut -d" " -f 1 | xargs -r pacman -Qi'
pqe() {
    pacman -Qe | fzf --no-preview --query="${1:-}" | cut -d" " -f 1 | xargs -r pacman -Qi
}
# Add this to your shell configuration file (~/.bashrc or ~/.zshrc)
# Requires 'bat' for previews (install via `brew install bat` or `apt get install bat`)
# alias fe='fzf -m --preview="bat --color=always {}" --bind "enter:become(nvim {+})" --prompt="Files > "'

alias ta='tmux a'
alias tls='tmux ls'
# alias tns='tmux new -s'
alias tns='tmux-sessionizer'
alias tks='tmux kill-session -t'

alias ydlls='yt-dlp --live-from-start -P ~/Downloads/'
alias ydlp='yt-dlp -o "%(playlist_title)s/%(playlist_index)s - %(title)s.%(ext)s" -P "~/Downloads/"'
alias ydlv='yt-dlp -f "bestvideo[height<=1080]+bestaudio/best[height<=1080]" --embed-subs --embed-thumbnail -P "~/Downloads/"'
alias ydlpq='yt-dlp -f "bestvideo[height<=1080]+bestaudio/best[height<=1080]" --embed-subs --embed-thumbnail --yes-playlist -o "%(playlist_title)s/%(playlist_index)s - %(title)s.%(ext)s" -P "~/Downloads/"'


##flutter binaries (updates as req.)
export PATH="$PATH:$HOME/dev/flutter/bin"
export CHROME_EXECUTABLE=/usr/sbin/google-chrome-stable

export ANDROID_HOME=$HOME/Android/Sdk
export ANDROID_SDK_ROOT=$HOME/Android/Sdk

export PATH=$PATH:$HOME/Android/Sdk/cmdline-tools/latest/bin
export PATH=$PATH:$ANDROID_HOME/platform-tools
export PATH=$PATH:$ANDROID_HOME/emulator
