if status is-interactive
    # 1. fzf.fish: include hidden files (dotfiles) but ignore .git directory
    set -gx fzf_fd_opts --hidden --follow --exclude .git

    # 2. done: suppress notifications for interactive editors/TUIs
    set -g __done_min_cmd_duration 5000
    set -g __done_exclude '^git (?!push|pull|fetch)' '^nvim' '^vim' '^yazi' '^btop' '^man' '^less'

    # 3. forgit: clean diff preview layout
    set -gx FORGIT_FZF_DEFAULT_OPTS "--height 80% --layout=reverse --border"
end
