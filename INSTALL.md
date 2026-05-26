# Omarchy Android (Root-Native Chroot) Installation Guide

This guide describes how to install Omarchy on a rooted Android device (e.g., Pixel 10 Pro) using a native **chroot**. This provides bare-metal CPU performance and direct hardware GPU acceleration (DRM/KMS) for the Hyprland compositor.

---

### 1. THE PREREQUISITES
**Apps Needed:**
1.  **Termux:** Install the latest F-Droid or GitHub release. **Do not use the Play Store version.**
2.  **Termux-X11:** Install the latest "universal" APK from [GitHub Releases](https://github.com/termux/termux-x11/releases).

**Android Settings:**
-   **Termux-X11:** Enable **"Display over other apps"** in Android system settings.
-   **Termux:** Pull down the notification shade and ensure you click **"Acquire wakelock"** to prevent Android from killing your session.

---

### 2. THE ARCH LINUX CHROOT SETUP
Open Termux and run these commands as root:

**Prepare the deployment:**
```bash
pkg install tsu curl tar -y
sudo su
mkdir -p /data/local/arch
cd /data/local/arch
```

**Download and Extract Arch Linux ARM:**
```bash
curl -LO http://os.archlinuxarm.org/os/ArchLinuxARM-aarch64-latest.tar.gz
tar -xvf ArchLinuxARM-aarch64-latest.tar.gz --numeric-owner
rm ArchLinuxARM-aarch64-latest.tar.gz
```

---

### 3. THE MOUNTING LOGIC (Hardware & IPC)

**CRITICAL:** You must bind-mount the Android host's hardware interfaces so Hyprland can access your screen and GPU.

```bash
# Core System
mount --bind /dev /data/local/arch/dev
mount --bind /dev/pts /data/local/arch/dev/pts
mount --bind /proc /data/local/arch/proc
mount --bind /sys /data/local/arch/sys

# GPU Access (Required for Hyprland Hardware Acceleration)
mount --bind /dev/dri /data/local/arch/dev/dri

# IPC & Socket Sharing (Termux-X11 Backend)
mount --bind /data/data/com.termux/files/usr/tmp /data/local/arch/tmp
```

---

### 4. CHROOT INTERNAL SETUP

Enter the environment and configure your user.

```bash
chroot /data/local/arch /bin/bash
```

**Inside the Arch terminal:**

```bash
# Initialize keyring
pacman-key --init
pacman-key --populate archlinuxarm
pacman -Syu --noconfirm
pacman -S sudo base-devel git --noconfirm

# Create non-root user (REQUIRED to build AUR packages)
useradd -m -G wheel omarch
passwd omarch
echo "%wheel ALL=(ALL:ALL) ALL" > /etc/sudoers.d/wheel
echo "nameserver 8.8.8.8" > /etc/resolv.conf

# Switch to the new user
su - omarch
```

---

### 5. INSTALLATION & LAUNCH

**Clone and Install:**

```bash
git clone https://github.com/yourusername/omarchy-android-fork.git
cd omarchy-android-fork
./install-android.sh
```

**Launch the Desktop:**

1. **Open the Termux-X11 app** on your phone (keep it in the background).
2. **Host Terminal (Termux):** Start the display daemon:

```bash
termux-x11 :1 -ac &
```

3. **Chroot Terminal:** Launch Hyprland with secure runtime permissions:

```bash
# Create and secure the runtime directory
mkdir -p ~/.xdg_run && chmod 0700 ~/.xdg_run

# Export variables
export DISPLAY=:1
export XDG_RUNTIME_DIR=~/.xdg_run

# Start Hyprland
Hyprland
```

---

### Why these fixes are necessary:
1.  **`/dev/dri` Bind:** Without this, Hyprland will try to use `llvmpipe` (software rendering), which is brutally slow. Binding this allows Hyprland to talk to the GPU directly.
2.  **`XDG_RUNTIME_DIR` logic:** Hyprland checks the owner and permissions of the directory defined in `XDG_RUNTIME_DIR`. If it's owned by the host's Termux user (via the `/tmp` bind mount), Hyprland will see that as a security risk and abort. Creating a dedicated `~/.xdg_run` *inside* the chroot fixes this.
3.  **Socket Isolation:** By bind-mounting the host's `/tmp`, Hyprland inside the chroot can actually talk to the Termux-X11 server running on the Android side of the fence.
