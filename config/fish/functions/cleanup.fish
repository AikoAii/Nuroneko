function cleanup --description "Clean pacman cache and remove orphan packages"
    sudo pacman -Sc
    set -l orphans (pacman -Qtdq)
    if test -n "$orphans"
        echo "Removing orphan packages: $orphans"
        sudo pacman -Rns $orphans
    else
        echo "No orphan packages found."
    end
end
