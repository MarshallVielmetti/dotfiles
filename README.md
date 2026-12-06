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

Install local configuration

```
stow zsh
chsh -s $(which zsh)
```

Run the `oh-my-zsh` installer

```bash
sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
```

Don't overwrite local install.

If setting the shell to zsh fails, you might have to modify ```.profile```. Append the following to the end of the file.

```bash
# Automatically launch Zsh for interactive sessions
if [ -n "$BASH_VERSION" ] && [ -z "$ZSH_VERSION" ]; then
    case $- in
        *i*)
            if command -v zsh >/dev/null 2>&1; then
                export SHELL="$(command -v zsh)"
                exec "$SHELL" -l
            fi
            ;;
    esac
fi
```

### SSH

For DASC Lab People

```bash
cd dotfiles
stow ssh
```

Now edit `~/.ssh/config`, and add

```bash
Include ~/.ssh/config.d/*.conf
```

It is configuded to work with an SSH key named ```dasc.pub```.
See the WiKi entry on how to set that up if unfamiliar.

### Codex

Headless remote control.

Run the codex installer

```bash
curl -fsSL https://chatgpt.com/codex/install.sh | sh
```

Verify remote control is available

```bash
codex --version
codex remote-control --help
```

Authenticate on the server

```bash
codex login --device-auth
```

Start the remote control daemon

```bash
codex remote-control start
```

and generate a pairing code

```bash
codex remote-control pair
```

Now to make it persistent across reboots, we add a daemon

```bash
mkdir -p ~/.config/systemd/user

cat > ~/.config/systemd/user/codex-remote.service <<EOF
[Unit]
Description=Codex Remote Control

[Service]
Type=oneshot
RemainAfterExit=yes
WorkingDirectory=%h
Environment="PATH=$PATH"
ExecStart=$(command -v codex) remote-control start
ExecStop=$(command -v codex) remote-control stop
Restart=on-failure
RestartSec=10
TimeoutStartSec=120

[Install]
WantedBy=default.target
EOF
```

now enable persistent services to run stuff for the user when you may be logged out e.g. after restart

```bash
sudo loginctl enable-linger "$(whoami)"
loginctl show-user "$(whoami)" -p Linger
```

The second command should output `Linger=yes`

Now enable the daemon

```bash
systemctl --user daemon-reload
systemctl --user enable --now codex-remote.service
```

## Stow

To copy the desired files into the right place, run

```
stow <service>
```

from

```
~/.dotfiles
```
