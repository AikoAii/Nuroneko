function mkfile --description "Create file with parent directories and open in editor"
    if test -z "$argv[1]"
        echo "Usage: mkfile <path/to/file>" >&2
        return 1
    end
    mkdir -p -- (dirname -- "$argv[1]")
    touch -- "$argv[1]"
    $EDITOR "$argv[1]"
end
