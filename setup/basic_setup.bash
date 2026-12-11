#!/bin/bash

if [[ ! -z $TMUX ]]; then
    # Don't run inside tmux or plugin installation will fail
    echo "Please quit tmux!" >&2
    exit 1
fi

set -e

# Bootstrap sdd
git clone https://github.com/pylipp/sdd /tmp/sdd
cd /tmp/sdd
./bootstrap.sh
mkdir -p ~/.config/sdd
ln -s ~/.files/sdd_apps ~/.config/sdd/apps
cd -

# Check for sudo rights of current user
if groups $USER | grep -q sudo; then
    # Assume Debian-based distro
    sudo apt-get update && sudo apt-get upgrade -y
    sudo apt-get install -y wget git
fi

systems=(aspire philipp-thinkpad)
if printf '%s\n' "${systems[@]}" | grep -q -P "$(hostname)"; then
    command -v nvim 2>&1 && nvim +PlugInstall +qa < /dev/tty

    command -v wget bash 2>&1 || { echo "sdd dependencies not installed"; exit 1; }
    ~/.local/bin/sdd install $(xargs < ~/.files/systems/"$(hostname)"/sdd.txt)
else
    echo "Unknown system..."
    echo "Installing some sdd apps..."
    ~/.local/bin/sdd install bat delta diff-so-fancy direnv fd fzf gh jq nvim ripgrep shellcheck symlinks
fi

# pipx install git+https://github.com/pylipp/virtualenvwrapper@96ecc8afe3d9fb059bf16babbe16a7af1dc4dd3c
# uv tool install td-watson financeager

echo "Set up .files/global_gituser!"
