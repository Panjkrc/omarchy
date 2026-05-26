#!/bin/bash
# install-android.sh - Omarchy Android Native Installer
# Production-grade implementation for aarch64 Android chroot/proot environments.

set -e
set -o pipefail

# 1. Environment Initialization
# Omarchy expects OMARCHY_PATH to point to its core files.
export OMARCHY_PATH="${OMARCHY_PATH:-$HOME/.local/share/omarchy}"
export PATH="$OMARCHY_PATH/bin:$PATH"

echo "-------------------------------------------------------"
echo " Omarchy Android Installer (aarch64) "
echo "-------------------------------------------------------"

mkdir -p "$OMARCHY_PATH"
mkdir -p "$HOME/.config"
mkdir -p "$HOME/.local/bin"

# 2. Native Package Installation (Arch ARM)
# Strictly core engine packages only - excluding PC-specific bloat.
CORE_PKGS=(
  hyprland uwsm xdg-desktop-portal-hyprland qt6-wayland
  waybar mako walker hyprlock hypridle swaybg swayosd-git
  bash jq gum fzf bat eza zoxide ripgrep fd starship fastfetch
  brightnessctl pamixer playerctl socat wl-clipboard imagemagick bc
)

echo "Installing core dependencies via pacman..."
if command -v pacman >/dev/null; then
  sudo pacman -S --noconfirm --needed "${CORE_PKGS[@]}"
else
  echo "Error: pacman not found. Ensure you are running in an Arch Linux aarch64 environment."
  exit 1
fi

# 3. Deploying Omarchy Core Engine
# We assume this script is run from the root of the fork.
echo "Deploying Omarchy engine files to $OMARCHY_PATH..."
cp -r bin config default themes "$OMARCHY_PATH/"

# Remove PC-only installer logic to keep the Android engine lightweight.
rm -rf "$OMARCHY_PATH/install"

# 4. Initializing User Configurations
# The 'refresh' pattern copies repo configs to ~/.config
echo "Initializing UI configurations..."
"$OMARCHY_PATH/bin/omarchy-refresh-hyprland"
"$OMARCHY_PATH/bin/omarchy-refresh-waybar"
"$OMARCHY_PATH/bin/omarchy-refresh-walker"
"$OMARCHY_PATH/bin/omarchy-refresh-hyprlock"
"$OMARCHY_PATH/bin/omarchy-refresh-hypridle"

# 5. Stamping Personal Overrides
# Overlays your personal dev tools and configs from the /overrides folder.
if [[ -d "./overrides" ]]; then
  echo "Applying personal overrides from ./overrides..."

  if [[ -d "./overrides/bin" ]]; then
    cp -rf ./overrides/bin/* "$HOME/.local/bin/"
  fi

  if [[ -d "./overrides/config" ]]; then
    cp -rf ./overrides/config/* "$HOME/.config/"
  fi
fi

# 6. Finalizing
echo "Applying default Omarchy theme..."
"$OMARCHY_PATH/bin/omarchy-theme-set" omarchy

echo "-------------------------------------------------------"
echo " INSTALLATION COMPLETE "
echo " Launch Omarchy with: uwsm start hyprland.desktop "
echo "-------------------------------------------------------"
