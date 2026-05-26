# Omarchy Android Installation Guide

This guide will walk you through the complete process of setting up a native Arch Linux environment on your Android phone and installing the Omarchy UI.

**Note:** This process requires a rooted Android device for optimal performance, though the `proot` method used here is highly compatible.

---

### 1. THE PREREQUISITES

Before starting, you must install the correct versions of the required apps. **Do not use the Google Play Store version of Termux**, as it is deprecated and will not work.

1.  **Termux:** Download the latest APK from [F-Droid](https://f-droid.org/en/packages/com.termux/) or the [Termux GitHub Releases](https://github.com/termux/termux-app/releases).
2.  **Termux-X11:** Download the latest "universal" APK from the [Termux-X11 GitHub Releases](https://github.com/termux/termux-x11/releases).
3.  **Android Settings:**
    -   Open your Android **Settings** > **Apps** > **Termux-X11**.
    -   Enable **"Display over other apps"** or **"Appear on top"**.
    -   Open Termux, pull down the notification shade, and ensure you click **"Acquire wakelock"** to prevent Android from killing the process in the background.

---

### 2. THE ARCH LINUX CHROOT SETUP

Open Termux and copy-paste these commands in order:

**Update Termux and install the Proot Distro manager:**
```bash
pkg update && pkg upgrade -y
pkg install proot-distro pulseaudio -y
```

**Install and login to Arch Linux:**
```bash
proot-distro install archlinux
proot-distro login archlinux
```

**Configure the non-root user (CRITICAL):**
Omarchy requires a non-root user to safely compile packages from the AUR. Replace `yourname` with your desired username.

```bash
# Update the core system
pacman -Syu --noconfirm
pacman -S sudo base-devel git --noconfirm

# Create the user
useradd -m -G wheel yourname
passwd yourname
# (Follow the prompts to set your password)

# Grant sudo privileges
echo "%wheel ALL=(ALL:ALL) ALL" > /etc/sudoers.d/wheel

# Switch to your new user
su - yourname
```

---

### 3. THE OMARCHY INSTALLATION

Now that you are logged in as your non-root user inside Arch Linux, you can install the Omarchy engine.

**Clone the repository:**
```bash
git clone https://github.com/yourusername/omarchy-android-fork.git
cd omarchy-android-fork
```

**Run the installer:**
```bash
./install-android.sh
```
*The installer will ask for your password to install system packages. Sit back while it configures the Wayland UI and Omarchy scripts.*

---

### 4. LAUNCHING THE ENVIRONMENT

To start the desktop, you must first launch the Termux-X11 app on your phone, then return to Termux to start the compositor.

1.  Open the **Termux-X11** app. It will show a black or blank screen—this is normal.
2.  Return to your **Termux** terminal (inside the Arch environment as your non-root user).
3.  **Run these commands to route the UI to the display server:**

```bash
# Setup environment variables
export DISPLAY=:1
export XDG_RUNTIME_DIR=${TMPDIR:-/tmp}
export WAYLAND_DISPLAY=wayland-0

# Start Omarchy
Hyprland
```

**Pro-Tip:** If the resolution looks incorrect, you can adjust the Termux-X11 app settings (scaling/resolution) by holding the back button or using the preferences menu within the Termux-X11 app before launching Hyprland.
