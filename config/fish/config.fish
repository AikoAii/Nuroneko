fish_add_path -g ~/.local/bin ~/.cargo/bin

if type -q nvim
    set -gx EDITOR nvim
else if type -q vim
    set -gx EDITOR vim
else
    set -gx EDITOR nano
end
set -gx VISUAL $EDITOR

if type -q bat
    set -gx MANPAGER "sh -c 'col -bx | bat -l man -p'"
end

if type -q fd
    set -gx FZF_DEFAULT_COMMAND "fd --type f --hidden --follow --exclude .git"
end

set -gx TLDR_COLOR_NAME magenta
set -gx TLDR_COLOR_DESCRIPTION white
set -gx TLDR_COLOR_EXAMPLE cyan
set -gx TLDR_COLOR_COMMAND red

if status is-interactive
    set -g fish_greeting
    ulimit -c 0

    type -q starship; and starship init fish | source
    type -q zoxide; and zoxide init fish | source
end
