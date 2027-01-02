#! /bin/bash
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
if [[ ! -e $SUDO_HOME/.config/nvim/ ]]; then
    mkdir -p $SUDO_HOME/.config/nvim/
    mkdir -p $HOME/.config/nvim
fi
read -p "Replace neovim init.lua? (Adds Lazy.nvim, mini.files, etc.) [Y/n]" response
case $response in [yY][eE][sS]|[yY]|'')

    touch $SUDO_HOME/.config/nvim/init.lua
    touch $HOME/.config/nvim/init.lua
    #insert settings into neovim startup e.g. syntax hightlighting and line numbering
    cat >$SUDO_HOME/.config/nvim/init.lua <<EOF
    vim.o.number=true
    vim.o.smartindent=true
    vim.cmd('syntax enable')
    -- Bootstrap lazy.nvim
    local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
    if not (vim.uv or vim.loop).fs_stat(lazypath) then
      local lazyrepo = "https://github.com/folke/lazy.nvim.git"
      local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
      if vim.v.shell_error ~= 0 then
        vim.api.nvim_echo({
          { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
          { out, "WarningMsg" },
          { "\nPress any key to exit..." },
        }, true, {})
        vim.fn.getchar()
        os.exit(1)
      end
    end
    vim.opt.rtp:prepend(lazypath)
    
    vim.g.mapleader = " "
    vim.g.maplocalleader = "\\\\"
    
    -- Setup lazy.nvim
    require("lazy").setup({
      spec = {
            {'nvim-mini/mini.nvim', version=false},
            {'nvim-mini/mini.files', version='*'},
      },
      -- Configure any other settings here. See the documentation for more details.
      -- colorscheme that will be used when installing plugins.
      install = { colorscheme = { "habamax" } },
      -- automatically check for plugin updates
      checker = { enabled = true },
    })
    vim.api.nvim_create_user_command('Files', function() vim.cmd('lua MiniFiles.open()') end, {})
    EOF
    #------ end of file -----------------------------
;;
    *)
    echo "neovim configs stays unchanged."
esac

#start tmux session
su -c 'tmux new-session \; \
    rename-window "Logs"\; split-window -h\; \
    rename-window "Process"\; split-window -v \; \
    rename-window "Responses"\;' $SUDO_USER
