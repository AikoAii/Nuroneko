# --- MODERN CLI ---
alias ls="eza --icons --group-directories-first"
alias ll="eza -lh --icons --git --group-directories-first"
alias la="eza -lah --icons --git --group-directories-first"
alias lt="eza --tree --level=2 --icons"
alias b="bat"
alias mk="mkdir -pv"
alias nurofetch="fastfetch"

# --- SYSTEM & MONITORING ---
alias cl="clear"
alias q="exit"
alias reload="exec fish"
alias fast="fastfetch"
alias top="btop"
alias df="df -h"
alias free="free -h"
alias ip="ip -c"
alias ports="ss -tulnp"

# --- EDITORS & FILE MANAGER ---
alias n="nvim"
alias za="zeditor"
alias yy="yazi ."
alias drag="ripdrag"

# --- SEARCH ---
alias rg="rg --smart-case"
alias fd="fd --hidden --follow"
alias ff="fd | fzf"

# --- NETWORK & WAYLAND CLIPBOARD ---
alias ssh="kitty +kitten ssh"
alias pi="gping google.com 1.1.1.1"
alias cu="curlie"
alias cb="wl-copy"
alias cv="wl-paste"

# --- QUICK CONFIG ACCESS ---
alias fishcfg="nvim ~/.config/fish/config.fish"
alias abbrcfg="nvim ~/.config/fish/conf.d/abbrs.fish"
