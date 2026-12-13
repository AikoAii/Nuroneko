function bak --description "Create a timestamped backup of a file or directory"
    if not test -e "$argv[1]"
        echo "Target tidak ditemukan: $argv[1]" >&2
        return 1
    end
    set -l clean_name (string trim --right --chars=/ -- "$argv[1]")
    set -l stamp (date "+%Y%m%d-%H%M%S")
    cp -r -- "$clean_name" "$clean_name.$stamp.bak"
    echo "Backup dibuat: $clean_name.$stamp.bak"
end
