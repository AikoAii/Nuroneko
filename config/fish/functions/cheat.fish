function cheat --description "Display command cheatsheet from cheat.sh"
    if test -z "$argv[1]"
        echo "Usage: cheat <topic>" >&2
        return 1
    end
    curl -s "https://cheat.sh/$argv[1]"
end
