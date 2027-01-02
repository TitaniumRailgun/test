#! /bin/sh
#Installing and Setting up Neovim termux, their configs, and Yazi

#source /etc/os-release to get distribution
. /etc/os-release

set -eu
if [ $(id -u) -ne 0 ]; then
    echo 'Please run as root.'
    exit
fi

#handle installs differently for each distro
case $ID in
fedora)
    #enable the yazi repository in dnf
    dnf copr enable --assumeyes lihaohong/yazi
    sudo dnf install --assumeyes neovim tmux yazi
    ;;
ubuntu | debian)
    #yazi installation setup yanked straight from the yazi website
    curl -fsSL https://yazi-rs.github.io/builds/yazi-keyring.gpg | sudo tee /usr/share/keyrings/yazi-keyring.gpg >/dev/null
    echo 'deb [signed-by=/usr/share/keyrings/yazi-keyring.gpg] https://yazi-rs.github.io/builds/ stable main' | sudo tee /etc/apt/sources.list.d/yazi.list >/dev/null
    sudo apt update
    sudo apt-get install -y yazi neovim tmux
    ;;
esac

tmux new-session \; \
    split-window -h\; \
    split-window -v \; \
    send-keys "journalctl -f"\;attach
