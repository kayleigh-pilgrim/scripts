#!/usr/bin/env bash

# Colors
YELLOW='\033[0;33m'
RED='\033[0;31m'
NC='\033[0m'

function msg() {
    echo -e "${YELLOW}"
    echo "🚀 $1"
    echo -e "${NC}"
}

function error() {
    echo -e "${RED}"
    echo "🛑 $1"
    echo -e "${NC}"
}

msg "Starting global system update"

msg "Updating and cleaning system packages"
# rate mirrors if overwritten by update
#sudo cachyos-rate-mirrors
paru -Syu # Update
#paru -Sc # Clean uninstalled packages cache and old versions
sudo pacman -Rs $(sudo pacman -Qdtq) # Remove dependencies that are no longer needed (list them with pacman -Qdt)

#msg "Updating snap packages"
#sudo snap refresh 

# Python
if command -v pipx &> /dev/null; then
    msg "Updating global python apps with pipx"
    pipx upgrade-all
fi

# LuaRocks
if command -v luarocks &> /dev/null; then
    msg "Updating LuaRocks"
    for rock in $(luarocks list --outdated --porcelain | cut -f1); do
        msg "Upgrading ${}rock}"
        sudo luarocks install "$rock"
    done
fi

# Rust (Cargo)
if command -v cargo &> /dev/null; then
    msg "Updating Cargo binaries"
    cargo install-update -a
fi

# Composer
if command -v composer &> /dev/null; then
    msg "Updating composer and global packages"
    composer self-update
    composer global update
fi

# .pacnew Check
PACNEW=$(find /etc -regextype posix-extended -regex ".+\.pac(new|save)" 2>/dev/null)
if [ -n "$PACNEW" ]; then
    error "WARNING: The following configuration updates require your attention:"
    echo "$PACNEW"
    msg "Tip: Use 'pacdiff' or 'meld' to merge these changes."
fi

msg "Global system update complete!"
