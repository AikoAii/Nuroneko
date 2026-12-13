function serve --description "Start local Python HTTP server on optional port"
    set -l port 8000
    if test -n "$argv[1]"
        set port $argv[1]
    end
    python -m http.server $port
end
