function venv --description "Create (if missing) and activate Python .venv"
    if not test -d .venv
        echo "Creating virtual environment .venv..."
        python -m venv .venv; or return 1
    end
    source .venv/bin/activate.fish
end
