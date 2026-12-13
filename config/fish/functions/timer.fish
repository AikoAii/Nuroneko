function timer --description "Countdown timer with desktop notification"
    if test -z "$argv[1]"
        echo "Usage: timer <seconds>" >&2
        return 1
    end
    set -l secs $argv[1]
    echo "Timer running for $secs seconds..."
    sleep $secs
    if type -q notify-send
        notify-send -u normal "Timer Finished" "$secs seconds elapsed."
    end
    printf "\a"
    echo "Time's up!"
end
