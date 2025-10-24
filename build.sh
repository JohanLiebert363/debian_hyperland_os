#!/bin/bash
# =========================
# FSOCIETY_OS Minimal Hyprland Builder
# =========================
# This script sets up live-build for a minimal Debian ISO
# with Hyprland and essential apps.

set -e

# -------------------------
# Step 0: Ensure prerequisites
# -------------------------
echo "[+] Installing build dependencies..."
sudo apt update
sudo apt install -y live-build debootstrap git curl sudo

# -------------------------
# Step 1: Create workspace
# -------------------------
WORKDIR="$HOME/edinOS"
mkdir -p "$WORKDIR"
cd "$WORKDIR"

echo "[+] Initializing live-build config..."
lb config --distribution sid --debian-installer live \
          --binary-images iso-hybrid \
          --apt-indices true \
          --archive-areas "main contrib non-free"

# -------------------------
# Step 2: Add package list
# -------------------------
mkdir -p config/package-lists
cat > config/package-lists/custom.list.chroot <<EOL
# Kernel & system
linux-image-amd64
systemd
dbus
seatd

# Wayland stack
wlroots
wayland-protocols
xdg-desktop-portal-wlr
pipewire
wireplumber

# Hyprland GUI
hyprland

# Essentials
foot
thunar
waybar
wofi
swaybg
network-manager
network-manager-gnome
firefox-esr
nano
vim
EOL

# -------------------------
# Step 3: Add default configs
# -------------------------
mkdir -p config/includes.chroot/etc/skel/.config/hypr
cat > config/includes.chroot/etc/skel/.config/hypr/hyprland.conf <<EOL
monitor=,preferred,auto,1
exec-once = waybar & nm-applet &
input {
    kb_layout = us
}
general {
    gaps_in = 5
    border_size = 2
}
EOL

# -------------------------
# Step 4: Build ISO
# -------------------------
echo "[+] Building ISO... this may take a while (~30-90 min)"
sudo lb build

echo "[+] Build finished!"
echo "ISO is located at $WORKDIR/binary.hybrid.iso"
