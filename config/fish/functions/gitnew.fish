function gitnew --description "Initialize Git repository and create initial commit"
    git init -b main
    git add .
    git commit -m "chore: initial commit"
end
