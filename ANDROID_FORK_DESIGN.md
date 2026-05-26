### Architecture Design Document: Omarchy Android (aarch64) Fork

This document provides the technical specification for building and maintaining a native ARM fork of Omarchy for Android, optimized for performance and hardware acceleration.

---

### 1. SYSTEM ARCHITECTURE & COMPONENT MAP

**Android Hardware-to-UI Data Flow:**
1.  **Kernel Layer:** Android Linux Kernel (rooted) provides access to DRM/KMS via `/dev/dri`.
2.  **Display Bridge:** Hyprland interacts with display hardware natively through the `/dev/dri` bind-mount for GPU acceleration.
3.  **Compositor:** Hyprland (aarch64) serves as the core Wayland compositor, rendering to the Termux-X11 backend.
4.  **UI Layers:** `Waybar`, `Mako`, and `SwayOSD` are initialized as layer-shell clients.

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
- **AUR Support:** Detects `root` and warns that AUR packages (Walker, SwayOSD) require a non-privileged user for building.
- **Engine Deployment:** Moves Omarchy's core engine and validation tests to the local system.
- **Bloat Stripping:** Completely removes the x86 `install/` logic.
- **Override Stamping:** Applies custom configurations from the `overrides/` folder.

---

### 3. THE REPOSITORY SPECIFICATION & DIRECTORY LAYOUT

```text
omarchy-android-fork/
├── .git/
├── LICENSE                 # MIT License + Non-Commercial Clause
├── ANDROID_FORK_DESIGN.md  # [Current Document]
├── INSTALL.md              # [Verified Tutorial]
├── install-android.sh      # Native aarch64 installer
├── sync-upstream.sh        # Automated maintenance tool (git restore)
├── test/                   # [UPSTREAM] Required for sync validation
├── bin/                    # [UPSTREAM] Omarchy core scripts
├── config/                 # [UPSTREAM] Default UI configs
├── default/                # [UPSTREAM] Theming templates
├── themes/                 # [UPSTREAM] Official themes
└── overrides/              # [CUSTOM] Your personal overrides
```

---

### 4. UPSTREAM SYNC & AUTOMATED MAINTENANCE BLUEPRINT

**Git Updates Pipeline:**
Pull features from Omarchy without overwriting your Android engine:

```bash
git remote add upstream https://github.com/basecamp/omarchy.git
git fetch upstream
git merge upstream/main --no-commit
git restore --source=HEAD -- install-android.sh sync-upstream.sh overrides/ LICENSE
git commit -m "Sync upstream features"
```

**Architectural Safeguards:**
- **IPC Connectivity:** Ensured via bind-mounting host Termux `$PREFIX/tmp` to chroot `/tmp`.
- **GPU Acceleration:** Enabled by bind-mounting `/dev/dri` to the chroot.
- **Security Compliance:** Hyprland requires `XDG_RUNTIME_DIR` to be owned by the current user with `0700` permissions. This is handled by creating `~/.xdg_run` inside the chroot.
