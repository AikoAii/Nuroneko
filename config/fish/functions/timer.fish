function timer --description "Countdown timer with desktop notification"
    if test -z "$argv[1]"
        echo "Usage: timer <seconds>" >&2
        return 1
    end
    set -l secs $argv[1]
    echo "Timer berjalan selama $secs detik..."
    sleep $secs
    if type -q notify-send
        notify-send -u normal "Timer Selesai" "Waktu $secs detik telah habis."
    end
    printf "\a"
    echo "Waktu habis!"
end
