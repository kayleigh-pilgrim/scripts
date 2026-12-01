#!/bin/bash

# Quick and dirty script that sets up a new Parrot installation to my standards on a laptop with nvidia GPU

# Full upgrade
sudo apt update
sudo apt full-upgrade

# Nvidia drivers
sudo apt install "linux-headers-$(uname-r)" dkms nvidia-driver nvidia-smi nvidia-settings nvidia-detect debsig-verify
sudo update-initramfs -u -k all

# Repos
cd ~/Downloads
# 1password
curl -sS https://downloads.1password.com/linux/keys/1password.asc | sudo gpg --dearmor --yes --output /usr/share/keyrings/1password-archive-keyring.gpg
echo 'deb [arch=amd64 signed-by=/usr/share/keyrings/1password-archive-keyring.gpg] https://downloads.1password.com/linux/debian/amd64 stable main' | sudo tee /etc/apt/sources.list.d/1password.list
sudo mkdir -p /etc/debsig/policies/AC2D62742012EA22
curl -sS https://downloads.1password.com/linux/debian/debsig/1password.pol | sudo tee /etc/debsig/policies/AC2D62742012EA22/1password.pol >/dev/null
sudo mkdir -p /usr/share/debsig/keyrings/AC2D62742012EA22
curl -sS https://downloads.1password.com/linux/keys/1password.asc | sudo gpg --dearmor --yes --output /usr/share/debsig/keyrings/AC2D62742012EA22/debsig.gpg
# Virtualbox
sudo install -d -m 0755 /etc/apt/keyrings
curl -fsSL https://www.virtualbox.org/download/oracle_vbox_2016.asc | sudo gpg --dearmor --yes -o /etc/apt/keyrings/oracle-virtualbox-2016.gpg
echo "deb [arch=amd64 signed-by=/etc/apt/keyrings/oracle-virtualbox-2016.gpg] https://download.virtualbox.org/virtualbox/debian trixie contrib" | sudo tee /etc/apt/sources.list.d/virtualbox.list
# VS Code
wget -qO- https://packages.microsoft.com/keys/microsoft.asc | sudo gpg --dearmor -o /usr/share/keyrings/microsoft.gpg
sudo tee /etc/apt/sources.list.d/vscode.sources >/dev/null <<'EOF'
Types: deb
URIs: https://packages.microsoft.com/repos/code
Suites: stable
Components: main
Architectures: amd64 arm64 armhf
Signed-By: /usr/share/keyrings/microsoft.gpg
EOF

sudo apt update

# Apt install
sudo apt install \
nvidia-opencl-icd clinfo \ # nvidia CUDA
xsel \ # Needed for tailscale tray icon
1password 1password-cli \
terminator \
openvpn \
virtualbox-7.2 \ # TODO: what if the version changes? \
subfinder \ # find subdomains
telnet \
ftp \
testssl.sh \
azure-cli \
awscli \
bloodyad \
php-xml \
valgrind \
kdeconnect \
rustup \
kitty \
mc \
zsh \
luarocks \
composer \
npm \
nodejs \
nextcloud-desktop \
zoxide \
fzf \
ripgrep \
pinentry-qt \
ddate \
tree-sitter-cli \
fd-find \
code # vs code

# rustup
rustup default stable

# Google chrome
wget https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb
sudo apt install ./google-chrome-stable_current_amd64.deb
rm -f ./google-chrome-stable_current_amd64.deb

# Tailscale
curl -fsSL https://tailscale.com/install.sh | sh
sudo systemctl enable --now tailscaled
tailscale configure systray --enable-startup=systemd

# Virtualbox
sudo /sbin/vboxconfig
sudo modprobe vboxdrv
sudo usermod -aG vboxusers "$USER"

# Neovim
cargo install bob-nvim
$HOME/.cargo/bin/bob install stable
$HOME/.cargo/bin/bob use stable

# pwndbg
curl --proto '=https' --tlsv1.2 -LsSf 'https://install.pwndbg.re' | sh -s -- -t pwndbg-gdb

# Gef
bash -c "$(curl -fsSL https://gef.blah.cat/sh)"

# ZSH
sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
mkdir /home/kayleigh/.oh-my-zsh/custom/themes
cd /home/kayleigh/.oh-my-zsh/custom/themes
git clone https://github.com/romkatv/powerlevel10k.git
mkdir /home/kayleigh/.oh-my-zsh/custom/plugins
cd /home/kayleigh/.oh-my-zsh/custom/plugins
git clone https://github.com/zsh-users/zsh-autosuggestions.git
git clone https://github.com/zsh-users/zsh-syntax-highlighting.git
git clone https://github.com/zsh-users/zsh-history-substring-search.git

# NVM: Node
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.8/install.sh | bash
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion
nvm install --lts --latest-npm
nvm alias default 'lts/*'
nvm use default

# Deno
curl -fsSL https://deno.land/install.sh | sh

# TO DO AFTERWARDS
# - Login to 1password
# - Login to Google Chrome + add 1password
# - sudo tailscale up
# - Dotfiles repo
# - Install gpg cert

# ON ASUS:
#sudo apt install libpam-mount
#sudo cryptsetup luksAddKey /dev/sda1
# Get outer uuid
#sudo cryptsetup luksUUID /dev/sda1
#sudo nano /etc/security/pam_mount.conf.xml
# Immediately before the final </pam_mount> line, add:
#<volume
#    user="kayleigh"
#    fstype="crypt"
#    path="/dev/disk/by-uuid/OUTER-LUKS-UUID"
#    mountpoint="/home/kayleigh/data"
#    options="nosuid,nodev"
#/>
# Replace OUTER-LUKS-UUID with the actual LUKS UUID.
