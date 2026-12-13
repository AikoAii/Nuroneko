function fish_should_add_to_history
    string match -qr '^\s' -- $argv[1]; and return 1
    string match -qr '^(ls|ll|la|lt|cl|clear|exit|pwd)(\s|$)' -- $argv[1]; and return 1
    return 0
end
