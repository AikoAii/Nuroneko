# --- QUICK NAVIGATION (use zoxide for everything else: 'z dirname') ---
abbr -a .. 'cd ..'
abbr -a ... 'cd ../..'
abbr -a prev 'cd -'

# --- GIT WORKFLOW ---
abbr -a g git
abbr -a gs 'git status -sb'
abbr -a gaa 'git add --all'
abbr -a --set-cursor=% gc 'git commit -m "%"'
abbr -a gca 'git commit --amend'
abbr -a gco 'git checkout'
abbr -a gb 'git branch'
abbr -a gp 'git push'
abbr -a gpl 'git pull'

# --- DEVELOPMENT & COMPILERS ---
abbr -a py python
abbr -a gpp 'g++ -std=c++23 -Wall -Wextra -Wpedantic'
abbr -a serve 'python -m http.server'

# --- PACKAGE & SERVICE MANAGEMENT ---
if type -q dinitctl
    abbr -a dnt 'sudo dinitctl'
end
abbr -a pac 'sudo pacman -S'
abbr -a update 'sudo pacman -Syu'
abbr -a remove 'sudo pacman -Rns'
abbr -a search 'pacman -Ss'
abbr -a orphan 'pacman -Qtdq'
abbr -a clean 'sudo pacman -Sc'
