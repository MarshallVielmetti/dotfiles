# Dotfiles

## First Time Setup (Ubuntu)
Install stow
```bash
sudo apt install stow git curl
```
### Neovim
```bash
sudo snap install nvim --classic
sudo apt update && sudo apt install nodejs npm
cd dotfiles
stow nvchad
```

Launch neovim, then run `:MasonInstallAll`

### Tmux
```bash
sudo apt install tmux
cd dotfiles
stow tmux
```

Open tmux, then enter <leader> -> Shift+I to install plugins

### Zsh
```bash
sudo apt update && sudo apt install zsh zplug zoxide fastfetch gawk
```

If install for fastfetch doesn't work, run
```bash
sudo add-apt-repository ppa:zhangsongcui3371/fastfetch
sudo apt update
sudo apt install fastfetch
```

Run the `oh-my-zsh` installer
```bash
sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
```

Install local configuration
```
stow zsh
chsh -s $(which zsh)
```

If setting the shell to zsh fails, you might have to modify ```.profile```.


## Stow
To copy the desired files into the right place, run
```
stow <service>
```
from 
```
~/.dotfiles
```


