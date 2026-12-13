function wget --wraps=wget --description "XDG-compliant wrapper for wget"
    mkdir -p "$HOME/.cache"
    command wget --hsts-file="$HOME/.cache/wget-hsts" $argv
end
