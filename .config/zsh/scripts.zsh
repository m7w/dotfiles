serve() {
    python3 -m http.server 8000
}

pacs() {
    rpm -qa --qf "%{NAME}\n" | fzf --preview 'zypper info {}' --preview-window=:hidden --bind=space:toggle-preview
}

open_with_fzf() {
    fd -t f -H -I | fzf -m --preview="xdg-mime query filetype {} | xargs xdg-mime query default" | xargs -r -d "\n" xdg-open 2>&-
}
cd_with_fzf() {
    cd $(fd -t d | fzf --preview="tree -L 1 {}" --preview-window=:hidden --bind "space:toggle-preview")
}
del_with_fzf() {
    fd . | fzf --bind "del:execute(rm {})"
}

git_squash_add_all() {
    commit=$(git log --oneline | fzf | awk '{ print $1 }')
    prepared_message=$(git log --format=%s $commit..HEAD)
    git reset --soft $commit && git add -A && git commit -e -m "$prepared_message"
}

git_checkout() {
    branch=$(git branch | fzf | awk '{ print $1 }')
    git checkout $branch
}

docker_stop() {
    container=$(docker container ls | tail -n +2 | fzf | awk '{ print $1 }')
    docker stop $container
}

docker_delete_dangling() {
    image_hash=$(docker image ls -f dangling=true | tail -n +2 | fzf | awk '{ print $3 }')
    docker rmi $image_hash
}

refresh_completions() {
    local comp_dir="$HOME/.local/share/zsh/completions"
    mkdir -p "$comp_dir"
  
    echo "Generating local CLI..."
    command -v wrangler &> /dev/null && wrangler complete zsh > "$comp_dir/_wrangler" && echo "✓ _wrangler"
    command -v mise &> /dev/null && mise completion zsh > "$comp_dir/_mise" && echo "✓ _mise"
    command -v kind &> /dev/null && kind completion zsh > "$comp_dir/_kind" && echo "✓ _kind"
    command -v kubectl &> /dev/null && kubectl completion zsh > "$comp_dir/_kubectl" && echo "✓ _kubectl"
    command -v helm &> /dev/null && helm completion zsh > "$comp_dir/_helm" && echo "✓ _helm"
    
    echo "Downloading scripts from GitHub..."
    curl -fsSL https://raw.githubusercontent.com/zsh-users/zsh-completions/master/src/_golang >$HOME/.local/share/zsh/completions/_golang
    curl -fsSL https://raw.githubusercontent.com/zsh-users/zsh-completions/master/src/_mvn >$HOME/.local/share/zsh/completions/_mvn
    curl -fsSL https://raw.githubusercontent.com/gradle/gradle-completion/master/_gradle >$HOME/.local/share/zsh/completions/_gradle
    curl -fsSL https://raw.githubusercontent.com/jupyter/jupyter_core/main/examples/completions-zsh >$HOME/.local/share/zsh/completions/_jupyter

    rm -f "${ZDOTDIR:-$HOME}"/.zcompdump*
    echo "Done! Run 'exec zsh' to reload."
}
