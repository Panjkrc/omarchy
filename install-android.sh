#!/bin/bash
# install-android.sh - Omarchy Android Native Installer (Corrected)
# Production-grade implementation for aarch64 Android chroot environments.

set -e
set -o pipefail

# 1. Environment Initialization
export OMARCHY_PATH="${OMARCHY_PATH:-$HOME/.local/share/omarchy}"
export PATH="$OMARCHY_PATH/bin:$PATH"

echo "-------------------------------------------------------"
echo " Omarchy Android Installer (aarch64) "
echo "-------------------------------------------------------"

mkdir -p "$OMARCHY_PATH"
mkdir -p "$HOME/.config"
mkdir -p "$HOME/.local/bin"

# 2. Package Lists
# Official Arch Linux ARM repositories
OFFICIAL_PKGS=(
  hyprland hyprlock hypridle waybar mako swaybg
  bash jq gum fzf bat eza zoxide ripgrep fd starship fastfetch
  brightnessctl pamixer playerctl socat wl-clipboard imagemagick bc
)

# Arch User Repository (AUR) packages
AUR_PKGS=(
  swayosd-git
  walker
)

# 3. Native Package Installation (Official)
echo "Installing official dependencies via pacman..."
if command -v pacman >/dev/null; then
  sudo pacman -S --noconfirm --needed "${OFFICIAL_PKGS[@]}"
else
  echo "Error: pacman not found. Ensure you are in an Arch Linux environment."
  exit 1
fi

# 4. AUR Package Installation (Non-root check required)
echo "Installing AUR dependencies..."
if [[ $EUID -eq 0 ]]; then
  echo "!! WARNING: AUR packages (swayosd, walker) cannot be built as root."
  echo "!! Please ensure 'yay' is configured for a non-root user or install them manually."
  echo "!! Skipping AUR step for now..."
else
  if command -v yay >/dev/null; then
    yay -S --noconfirm --needed "${AUR_PKGS[@]}"
  else
    echo "Warning: yay not found. Skipping AUR packages."
  fi
fi

# 5. Deploying Omarchy Core Engine
echo "Deploying Omarchy engine files to $OMARCHY_PATH..."
cp -r bin config default themes test "$OMARCHY_PATH/" # Added test/ for validation support

# Remove PC-only installer logic
rm -rf "$OMARCHY_PATH/install"

# 6. Initializing User Configurations
echo "Initializing UI configurations..."
"$OMARCHY_PATH/bin/omarchy-refresh-hyprland"
"$OMARCHY_PATH/bin/omarchy-refresh-waybar"
"$OMARCHY_PATH/bin/omarchy-refresh-walker"
"$OMARCHY_PATH/bin/omarchy-refresh-hyprlock"
"$OMARCHY_PATH/bin/omarchy-refresh-hypridle"

# 7. Stamping Personal Overrides
if [[ -d "./overrides" ]]; then
  echo "Applying personal overrides from ./overrides..."
  [[ -d "./overrides/bin" ]] && cp -rf ./overrides/bin/* "$HOME/.local/bin/"
  [[ -d "./overrides/config" ]] && cp -rf ./overrides/config/* "$HOME/.config/"
fi

# 8. Finalizing
echo "Applying default Omarchy theme..."
"$OMARCHY_PATH/bin/omarchy-theme-set" omarchy

echo "-------------------------------------------------------"
echo " INSTALLATION COMPLETE "
echo " Note: uwsm is disabled (requires systemd)."
echo " Launch Omarchy directly with: Hyprland "
echo " (Ensure your Wayland environment/Termux-X11 is active) "
echo "-------------------------------------------------------"
