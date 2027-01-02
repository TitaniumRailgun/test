#! /bin/sh
#Installing and Setting up Neovim termux, their configs, and Yazi

#source /etc/os-release to get distribution
. /etc/os-release
#checking sudo
set -eu
if [ $(id -u) -ne 0 ]; then
    echo 'Please run as sudo.'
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

#checking whether or not nvim folder in config exists
if [[! -e $SUDO_HOME/.config/nvim/]]; then
    mkdir $SUDO_HOME/.config/nvim/
fi

touch $SUDO_HOME/.config/nvim/init.lua
#insert settings into neovim startup e.g. syntax hightlighting and line numbering
cat >$SUDO_HOME/.config/nvim/init.lua <<EOF
vim.o.number=true
vim.o.smartindent=true
vim.cmd('syntax enable')
vim.pack.add({
{src = 'https://github.com/nvim-mini/mini.nvim', version='stable'},
})
EOF

#start tmux session
tmux new-session \; \
    rename-window "Logs"\; split-window -h\; \
    rename-window "Process"\; split-window -v \; \
    rename-window "Responses"\; send-keys "journalctl -f"\;
