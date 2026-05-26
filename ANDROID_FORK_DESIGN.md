### Architecture Design Document: Omarchy Android (aarch64) Fork

This document provides the complete technical specification for building and maintaining a lightweight, native ARM fork of Omarchy for rooted Android environments.

---

### 1. SYSTEM ARCHITECTURE & COMPONENT MAP

**Android Hardware-to-UI Data Flow:**
1.  **Kernel Layer:** Android Linux Kernel (rooted) provides access to `/dev/dri/cardX` (DRM/KMS).
2.  **Display Bridge:** Hyprland interacts directly with the DRM/KMS nodes or through a Wayland-over-Android bridge.
3.  **Compositor:** Hyprland (aarch64) serves as the core Wayland compositor.
4.  **UI Layers:** `Waybar` (Status), `Mako` (Notifications), and `SwayOSD` (On-screen display) are initialized as Layer-Shell clients.
5.  **Logic Engine:** Omarchy Bash scripts in `bin/` handle system state (battery, brightness, theme switching).

**Required Package Categorization (aarch64):**
| Category | Packages |
| :--- | :--- |
| **Core Window Management** | `hyprland`, `uwsm`, `xdg-desktop-portal-hyprland`, `qt6-wayland` |
| **Omarchy UI/TUI Utilities** | `waybar`, `mako`, `walker`, `hyprlock`, `hypridle`, `swayosd-git`, `swaybg`, `fastfetch` |
| **Script Engine (Strict)** | `bash`, `jq`, `gum`, `fzf`, `bat`, `eza`, `zoxide`, `ripgrep`, `fd`, `starship`, `socat`, `bc` |
| **Media & Hardware** | `brightnessctl`, `pamixer`, `playerctl`, `wl-clipboard`, `imagemagick`, `librsvg` |

**On-Demand Menu Installer Behavior:**
Omarchy’s `Install > Browser` menu (via `omarchy-install-browser`) is natively compatible with Android Arch layers. Since it calls `omarchy-pkg-add` (a wrapper for `pacman -S`), it will fetch the `aarch64` version of packages from the Arch Linux ARM repositories.

---

### 2. COMPLETE INSTALLATION ENGINE (`install-android.sh`)

The script is provided as a standalone executable in the repository root. It sequentially handles:
1. **Environment Initialization:** Sets `OMARCHY_PATH` and prepares directories.
2. **Package Sync:** Installs a curated list of native aarch64 dependencies.
3. **Core Extraction:** Moves Omarchy's script and config base to the local engine directory.
4. **Bloat Stripping:** Completely removes the x86 `install/` logic.
5. **UI Refresh:** Safely initializes user configurations in `~/.config/`.
6. **Override Stamping:** Applies personal development tools and configs from the `overrides/` folder.

---

### 3. THE REPOSITORY SPECIFICATION & DIRECTORY LAYOUT

```text
omarchy-android-fork/
├── .git/
├── LICENSE                 # MIT License + Non-Commercial Clause
├── ANDROID_FORK_DESIGN.md  # This Document
├── install-android.sh      # Production-grade installer
├── sync-upstream.sh        # Automated maintenance tool
├── bin/                    # [UPSTREAM] Omarchy core scripts
├── config/                 # [UPSTREAM] Default UI configs
├── default/                # [UPSTREAM] Theming templates
├── themes/                 # [UPSTREAM] Official themes
└── overrides/              # [CUSTOM] Your personal soul
    ├── bin/                # Custom binary tools (WezTerm, etc.)
    └── config/             # Your personal configurations
        ├── wezterm/
        ├── nvim/
        ├── tmux/
        └── starship.toml
```

---

### 4. UPSTREAM SYNC & AUTOMATED MAINTENANCE BLUEPRINT

**Git Updates Pipeline:**
Execute these commands to pull new features from Omarchy without overwriting your Android engine.

```bash
git remote add upstream https://github.com/basecamp/omarchy.git
git fetch upstream
git merge upstream/main --no-commit
git restore --source=HEAD -- install-android.sh sync-upstream.sh overrides/
git commit -m "Sync upstream features"
```

The `sync-upstream.sh` script automates this process, ensuring that any new upstream themes or Waybar modules are inherited while your specialized installation logic remains protected via a "layered mask" approach.
