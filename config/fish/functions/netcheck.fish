function netcheck --description "Check IP and DNS internet connectivity"
    if ping -c 1 -W 2 1.1.1.1 >/dev/null 2>&1
        if ping -c 1 -W 2 google.com >/dev/null 2>&1
            echo "Online (IP & DNS normal)"
        else
            echo "Terhubung ke internet, tetapi DNS bermasalah" >&2
            return 1
        end
    else
        echo "Offline (tidak ada koneksi jaringan)" >&2
        return 1
    end
end
