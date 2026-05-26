### Architecture Design Document: Omarchy Android (aarch64) Fork

This document provides the technical specification for building and maintaining a native ARM fork of Omarchy for Android.

---

### 1. SYSTEM ARCHITECTURE & COMPONENT MAP

**Android Hardware-to-UI Data Flow:**
1.  **Kernel Layer:** Android Linux Kernel (rooted) provides access to DRM/KMS.
2.  **Display Bridge:** Hyprland interacts with display hardware natively or via Termux-X11.
3.  **Compositor:** Hyprland (aarch64) serves as the core Wayland compositor.
4.  **UI Layers:** `Waybar`, `Mako`, and `SwayOSD` are initialized as clients.

**Required Package Categorization (aarch64):**
| Category | Packages |
| :--- | :--- |
| **Core Window Management** | `hyprland`, `xdg-desktop-portal-hyprland`, `qt6-wayland` |
| **Omarchy UI/TUI Utilities** | `waybar`, `mako`, `walker`, `hyprlock`, `hypridle`, `swayosd-git`, `swaybg`, `fastfetch` |
| **Script Engine (Strict)** | `bash`, `jq`, `gum`, `fzf`, `bat`, `eza`, `zoxide`, `ripgrep`, `fd`, `starship`, `socat`, `bc` |
| **Media & Hardware** | `brightnessctl`, `pamixer`, `playerctl`, `wl-clipboard`, `imagemagick` |

---

### 2. COMPLETE INSTALLATION ENGINE (`install-android.sh`)

The standalone installer handles:
- **Package Sync:** Installs official aarch64 dependencies via `pacman`.
- **AUR Support:** Warns if running as root, as AUR packages (Walker, SwayOSD) require a non-privileged user.
- **Engine Deployment:** Moves Omarchy's core engine and **validation tests** to the local system.
- **Bloat Stripping:** Completely removes the x86 `install/` logic.
- **Override Stamping:** Applies configurations from the `overrides/` folder.

---

### 3. THE REPOSITORY SPECIFICATION & DIRECTORY LAYOUT

```text
omarchy-android-fork/
├── .git/
├── LICENSE                 # MIT License + Non-Commercial Clause
├── ANDROID_FORK_DESIGN.md  # Corrected Design Document
├── install-android.sh      # Updated script (Non-root AUR check, No uwsm)
├── sync-upstream.sh        # Updated script (git restore)
├── test/                   # [UPSTREAM] Required for sync validation
├── bin/                    # [UPSTREAM] Omarchy core scripts
├── config/                 # [UPSTREAM] Default UI configs
├── default/                # [UPSTREAM] Theming templates
├── themes/                 # [UPSTREAM] Official themes
└── overrides/              # [CUSTOM] Your personal soul
```

---

### 4. UPSTREAM SYNC & AUTOMATED MAINTENANCE BLUEPRINT

**Git Updates Pipeline:**
Pull features from Omarchy without overwriting your Android engine:

```bash
git remote add upstream https://github.com/basecamp/omarchy.git
git fetch upstream
git merge upstream/main --no-commit
git restore --source=HEAD -- install-android.sh sync-upstream.sh overrides/
git commit -m "Sync upstream features"
```

The `sync-upstream.sh` script automates this process using modern `git restore` commands and validates the engine state using `test/omarchy-cli-test.sh`.
