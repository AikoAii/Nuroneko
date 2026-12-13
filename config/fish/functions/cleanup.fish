function cleanup --description "Clean pacman cache and remove orphan packages"
    sudo pacman -Sc
    set -l orphans (pacman -Qtdq)
    if test -n "$orphans"
        echo "Menghapus paket orphan: $orphans"
        sudo pacman -Rns $orphans
    else
        echo "Tidak ada paket orphan."
    end
end
