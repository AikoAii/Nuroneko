1function netcheck --description "Check IP and DNS internet connectivity"
    if ping -c 1 -W 2 1.1.1.1 >/dev/null 2>&1
        if ping -c 1 -W 2 google.com >/dev/null 2>&1
            echo "Online (IP & DNS OK)"
        else
            echo "Connected to network, but DNS resolution failed" >&2
            return 1
        end
    else
        echo "Offline (no network connection)" >&2
        return 1
    end
end
