# --- 1. ENVIRONMENT VARIABLES & PATH ---
# Manajemen PATH otomatis tanpa duplikasi (menggantikan string split + uniq)
fish_add_path -g ~/.local/bin ~/.cargo/bin

# Deteksi editor default secara otomatis
if type -q nvim
    set -gx EDITOR nvim
else if type -q vim
    set -gx EDITOR vim
else
    set -gx EDITOR nano
end
set -gx VISUAL $EDITOR

# Warna halaman dokumentasi 'man' menggunakan bat
set -gx MANPAGER "sh -c 'col -bx | bat -l man -p'"

# Mesin pencari default fzf menggunakan fd
set -gx FZF_DEFAULT_COMMAND "fd --type f --hidden --follow --exclude .git"

# Kustomisasi warna tldr (dipertahankan dari config lamamu)
set -gx TLDR_COLOR_NAME magenta
set -gx TLDR_COLOR_DESCRIPTION white
set -gx TLDR_COLOR_EXAMPLE cyan
set -gx TLDR_COLOR_COMMAND red

# --- 2. INTERACTIVE SESSION ---
if status is-interactive
    # Matikan pesan sambutan bawaan Fish
    set -g fish_greeting

    # Cegah pembuatan file core dump saat program C/C++ crash
    ulimit -c 0

    # Aktifkan prompt Starship & navigasi pintar zoxide
    starship init fish | source
    zoxide init fish | source
end
