#!/bin/bash
#
# Ultimate Unified Debian Setup Script for Termux (V13.1 Masterclass)
# Features: VIP TUI, Native Adreno KGSL (Freedreno/Turnip) & VirGL GPU Accel,
#           Antigravity 2.0 (Auto-Latest), Box64, DX12, Android Integration,
#           Double-Click EXE, Zenity Software Center
#
set -e

# --- Color Definitions ---
C_BLUE='\033[1;34m'
C_GREEN='\033[1;32m'
C_YELLOW='\033[1;33m'
C_CYAN='\033[1;36m'
C_RED='\033[1;31m'
C_RESET='\033[0m'

# Restore clean terminal and release wake-lock on exit
trap 'stty sane 2>/dev/null || true; termux-wake-unlock 2>/dev/null || true' EXIT
termux-wake-lock 2>/dev/null || true

# --- Helper: Safe Dialog Wrapper (never crashes under set -e on Cancel/ESC) ---
run_dialog() {
    local out
    set +e
    out=$(dialog "$@" 3>&1 1>&2 2>&3)
    local rc=$?
    set -e
    if [ $rc -eq 0 ]; then
        printf '%s' "$out"
    fi
    return 0
}

# --- Welcome Message ---
clear 2>/dev/null || true
echo -e "${C_CYAN}"
cat << "EOF"
  ______      __            ___  ___  _____  _____ 
 |  ____|    / _|          |__ \|__ \| ____|| ____|
 | |__   _ _| |_ __ _ _ __    ) |  ) | |__  | |__  
 |  __| | '__|  _/ _` | '_ \ / /  / /|___ \ |___ \ 
 | |____| |  | || (_| | | | / /_ / /_ ___) | ___) |
 |______|_|  |_| \__,_|_| |_\____\____|____/ |____/ 

EOF
echo -e "\n${C_GREEN}Welcome to the Ultimate OS Setup (V13.1)${C_RESET}"
echo "Configuring a fast, lightweight, hardware-accelerated Debian environment..."
echo ""

# Detect Host Architecture
HOST_ARCH=$(uname -m)
echo -e "Detected Architecture: ${C_YELLOW}$HOST_ARCH${C_RESET}"
if [ "$HOST_ARCH" != "aarch64" ] && [ "$HOST_ARCH" != "arm64" ] && [ "$HOST_ARCH" != "x86_64" ]; then
    echo -e "${C_RED}Error: Architecture $HOST_ARCH is not supported. Required: ARM64 or x86_64.${C_RESET}"
    exit 1
fi

# Request Android Storage Permission (skip prompt if already configured)
if [ ! -d "$HOME/storage" ]; then
    echo -e "${C_BLUE}>>> Requesting Android Storage Permissions (for Desktop integration)...${C_RESET}"
    termux-setup-storage || true
    sleep 2
fi

echo -e "${C_BLUE}>>> Initializing VIP Setup UI...${C_RESET}"
pkg update -y > /dev/null 2>&1 || true
pkg install dialog -y > /dev/null 2>&1 || true

# --- [1] Phantom Process Check ---
echo -e "\n${C_BLUE}>>> [1/8] Android System Check...${C_RESET}"
API_LEVEL=$(getprop ro.build.version.sdk 2>/dev/null || echo "0")
if [ "$API_LEVEL" -ge 31 ] 2>/dev/null; then
    echo -e "${C_RED}WARNING: Android 12+ detected (API $API_LEVEL)!${C_RESET}"
    echo "Android's Phantom Process Killer WILL terminate Termux during heavy use."
    echo -e "To fix this permanently, run this command from a PC via ADB (or disable 'Child process restrictions' in Developer Options):"
    echo -e "${C_YELLOW}adb shell \"/system/bin/device_config put activity_manager max_phantom_processes 2147483647\"${C_RESET}"
    echo ""
    read -r -p "Press Enter to acknowledge and continue..." || true
else
    echo "Android version looks good. No Phantom Process issues expected."
fi

# --- [2] User Configuration Prompts (VIP UI) ---
DISP_CHOICE=$(run_dialog --backtitle "Ultimate OS Setup (V13.1)" --title "Display Server" --menu "Choose your Display Server:" 15 62 3 \
    "1" "VNC Only (Stable)" \
    "2" "Termux-X11 (Hardware Accel - Recommended)" \
    "3" "Both (Termux-X11 + VNC)")
DISP_CHOICE=${DISP_CHOICE:-2}

WANT_VNC=false
WANT_X11=false
if [ "$DISP_CHOICE" == "1" ]; then WANT_VNC=true; fi
if [ "$DISP_CHOICE" == "2" ]; then WANT_X11=true; fi
if [ "$DISP_CHOICE" == "3" ]; then WANT_VNC=true; WANT_X11=true; fi

if $WANT_X11; then
    HW_CHOICE=$(run_dialog --backtitle "Ultimate OS Setup (V13.1)" --title "Hardware Acceleration" --menu "Select GPU Acceleration (Termux-X11):" 15 76 3 \
        "1" "Snapdragon/Adreno (Native KGSL Freedreno + Turnip) - Pad 7 / Poco F3" \
        "2" "Universal (VirGL) - Mali / Exynos / MediaTek GPUs" \
        "3" "None (Lightweight Software Rendering)")
    HW_CHOICE=${HW_CHOICE:-1}
else
    HW_CHOICE=3
fi

DE_CHOICE=$(run_dialog --backtitle "Ultimate OS Setup (V13.1)" --title "Desktop Environment" --menu "Select your Desktop:" 15 62 3 \
    "1" "XFCE4 (Light, Balanced & Touch-Friendly)" \
    "2" "LXQt (Ultra-lightweight battery saver)" \
    "3" "i3wm (Keyboard-driven minimalism)")
DE_CHOICE=${DE_CHOICE:-1}

TOUCH_CHOICE=$(run_dialog --backtitle "Ultimate OS Setup (V13.1)" --title "UI Scaling & Touch" --menu "Select UI Mode:" 15 65 2 \
    "1" "Tablet Mode (High DPI 144, On-Screen Keyboard)" \
    "2" "Desktop Mode (Standard Mouse/Keyboard)")
TOUCH_CHOICE=${TOUCH_CHOICE:-1}

BROW_CHOICE=$(run_dialog --backtitle "Ultimate OS Setup (V13.1)" --title "Web Browser" --menu "Select Web Browser:" 15 62 4 \
    "1" "Firefox ESR (Standard & Stable)" \
    "2" "Chromium (Hardware Accelerated)" \
    "3" "Both" \
    "4" "None (Lightest)")
BROW_CHOICE=${BROW_CHOICE:-1}

IDE_CHOICES=$(run_dialog --backtitle "Ultimate OS Setup (V13.1)" --title "AI Code Editors & IDE Hub" --checklist "Select AI Editors to install (Space to toggle, Enter to confirm):" 18 70 4 \
    "1" "Google Antigravity 2.0 (Auto-Latest)" ON \
    "2" "Cursor IDE" OFF \
    "3" "Visual Studio Code" OFF \
    "4" "Reasonix Desktop App" OFF)

CLI_CHOICES=$(run_dialog --backtitle "Ultimate OS Setup (V13.1)" --title "CLI Coding Agents" --checklist "Select Terminal AI Agents to install (Space to toggle):" 16 65 3 \
    "1" "Google Antigravity CLI (agy)" ON \
    "2" "Aider (Python)" OFF \
    "3" "Reasonix CLI" OFF)

GAMING_CHOICE=$(run_dialog --backtitle "Ultimate OS Setup (V13.1)" --title "Windows Emulation" --menu "Install Windows Emulation (Box64 + Wine WoW64 + DXVK)?" 15 64 2 \
    "1" "Yes (Box64 + Wine + Winetricks)" \
    "2" "No (Lighter & Faster Setup)")
GAMING_CHOICE=${GAMING_CHOICE:-2}

DEV_CHOICE=$(run_dialog --backtitle "Ultimate OS Setup (V13.1)" --title "Developer Toolkit" --menu "Install compilers (Python, Node, Go, Rust)?" 15 60 2 \
    "1" "Yes" \
    "2" "No (Lighter)")
DEV_CHOICE=${DEV_CHOICE:-1}

while true; do
    set +e
    NEW_USER=$(dialog --backtitle "Ultimate OS Setup (V13.1)" --title "User Account" --inputbox "Please enter a lowercase username for Debian (e.g. erfan):" 10 56 "erfan" 3>&1 1>&2 2>&3)
    USER_RC=$?
    set -e
    if [ $USER_RC -ne 0 ]; then
        clear 2>/dev/null || true
        echo "Setup cancelled by user."
        exit 0
    fi
    if [[ "$NEW_USER" =~ ^[a-z_][a-z0-9_-]{0,31}$ ]]; then
        break
    else
        dialog --title "Invalid Username" --msgbox "Username must start with a lowercase letter or underscore and contain only lowercase letters, numbers, '-' or '_'." 9 55 || true
    fi
done

while true; do
    set +e
    NEW_PASS=$(dialog --backtitle "Ultimate OS Setup (V13.1)" --title "Password" --passwordbox "Enter a password for '$NEW_USER':" 10 50 3>&1 1>&2 2>&3)
    PASS_RC=$?
    set -e
    if [ $PASS_RC -ne 0 ]; then
        clear 2>/dev/null || true
        echo "Setup cancelled by user."
        exit 0
    fi
    set +e
    NEW_PASS_CONFIRM=$(dialog --backtitle "Ultimate OS Setup (V13.1)" --title "Confirm Password" --passwordbox "Retype password:" 10 50 3>&1 1>&2 2>&3)
    CONFIRM_RC=$?
    set -e
    if [ $CONFIRM_RC -ne 0 ]; then
        clear 2>/dev/null || true
        echo "Setup cancelled by user."
        exit 0
    fi
    if [ "$NEW_PASS" == "$NEW_PASS_CONFIRM" ] && [ -n "$NEW_PASS" ]; then
        break
    else
        dialog --title "Error" --msgbox "Passwords do not match or are empty. Please try again." 8 46 || true
    fi
done

clear 2>/dev/null || true

# --- [3] Base System Setup (in Termux) ---
echo -e "\n${C_BLUE}>>> [3/8] Setting up base packages in Termux...${C_RESET}"
pkg update -y && pkg upgrade -y -o Dpkg::Options::="--force-confdef" -o Dpkg::Options::="--force-confold" || true
pkg install proot-distro pulseaudio wget git curl tar zstd procps -y

if $WANT_X11; then
    echo "--> Installing Termux-X11 packages..."
    pkg install x11-repo -y
    pkg install termux-x11-nightly -y
    if [ "$HW_CHOICE" == "1" ] || [ "$HW_CHOICE" == "2" ]; then
        echo "--> Installing GPU bridge packages (VirGL fallback & Vulkan loader)..."
        pkg install virglrenderer-android -y || true
        if [ "$HW_CHOICE" == "1" ]; then
            pkg install vulkan-loader-android -y || true
        fi
    fi
fi

echo "--> Installing Debian 13 (Trixie) via proot-distro..."
if [ -d "$PREFIX/var/lib/proot-distro/containers/debian" ] || [ -d "$PREFIX/var/lib/proot-distro/installed-rootfs/debian" ]; then
    echo -e "${C_YELLOW}Existing Debian container detected. Updating configuration in place...${C_RESET}"
else
    LXC_ARCH="arm64"
    if [ "$HOST_ARCH" == "x86_64" ]; then LXC_ARCH="amd64"; fi
    proot-distro install -n debian public.ecr.aws/docker/library/debian:trixie \
        || proot-distro install -n debian debian:trixie \
        || proot-distro install debian \
        || {
            echo "Falling back to LinuxContainers official Debian Trixie rootfs..."
            LATEST_DIR=$(curl -fsSL "https://images.linuxcontainers.org/images/debian/trixie/${LXC_ARCH}/default/" | grep -oE 'href="[0-9]{8}_[0-9]{2}:[0-9]{2}/"' | tail -n 1 | cut -d'"' -f2)
            proot-distro install -n debian "https://images.linuxcontainers.org/images/debian/trixie/${LXC_ARCH}/default/${LATEST_DIR}rootfs.tar.xz"
        }
fi

# --- [4] Debian Configuration ---
echo -e "\n${C_BLUE}>>> [4/8] Configuring Debian environment...${C_RESET}"
run_in_debian() {
    proot-distro login debian --shared-tmp -- /bin/bash -c "$1"
}
run_as_user() {
    proot-distro login debian --user "$NEW_USER" --shared-tmp -- /bin/bash -c "$1"
}

echo "--> Optimizing package manager & auto-selecting fastest Debian mirror..."
run_in_debian "mkdir -p /etc/dpkg/dpkg.cfg.d /etc/apt/apt.conf.d && printf 'force-unsafe-io\n' > /etc/dpkg/dpkg.cfg.d/02apt-speedup && printf 'Acquire::Languages \"none\";\nAcquire::http::Pipeline-Depth \"0\";\nAcquire::http::Timeout \"15\";\nAcquire::ForceIPv4 \"true\";\nAcquire::Retries \"3\";\n' > /etc/apt/apt.conf.d/99speedup"

# Auto-detect Android timezone early (also keeps regional mirrors strictly scoped to local users)
ANDROID_TZ=$(getprop persist.sys.timezone 2>/dev/null || echo "UTC")
if [ -z "$ANDROID_TZ" ]; then ANDROID_TZ="UTC"; fi

# Parallel 4-second official mirror benchmark
MIRROR_TMP=$(mktemp -d "${TMPDIR:-/tmp}/mirror-test.XXXXXX")
DEB_ARCH="arm64"
if [ "$HOST_ARCH" == "x86_64" ]; then DEB_ARCH="amd64"; fi
CANDIDATE_MIRRORS=(
    "http://deb.debian.org/debian"
    "http://ftp.us.debian.org/debian"
    "http://ftp.de.debian.org/debian"
    "http://ftp.nl.debian.org/debian"
    "http://ftp.jp.debian.org/debian"
)
if [ "$ANDROID_TZ" == "Asia/Tehran" ]; then
    CANDIDATE_MIRRORS+=(
        "http://mirror.arvancloud.ir/debian"
        "http://mirror.mobinhost.com/debian"
        "http://mirror.aminidc.com/debian"
    )
fi
idx=0
for m in "${CANDIDATE_MIRRORS[@]}"; do
    (
        out=$(curl -4 -s -L -o /dev/null --max-time 4 -w "%{http_code} %{size_download} %{speed_download}" --range 0-524288 "$m/dists/trixie/main/binary-${DEB_ARCH}/Packages.xz" 2>/dev/null || echo "000 0 0")
        code=$(echo "$out" | awk '{print $1}')
        sz=$(echo "$out" | awk '{print $2}')
        spd=$(echo "$out" | awk '{printf "%d", $3}')
        if { [ "$code" = "200" ] || [ "$code" = "206" ]; } && [ "${sz:-0}" -ge 262144 ]; then
            echo "$spd $m" > "$MIRROR_TMP/$idx"
        fi
    ) &
    idx=$((idx + 1))
done
wait
BEST_LINE=$(cat "$MIRROR_TMP"/* 2>/dev/null | sort -nr | head -n 1 || true)
rm -rf "$MIRROR_TMP"
BEST_MIRROR=$(echo "$BEST_LINE" | awk '{print $2}')
BEST_SPEED_KB=$(echo "$BEST_LINE" | awk '{printf "%d", $1/1024}')

if [ -n "$BEST_MIRROR" ]; then
    echo -e "Fastest Debian mirror: ${C_GREEN}${BEST_MIRROR}${C_RESET} (~${BEST_SPEED_KB} KB/s)"
    SEC_CANDIDATE="${BEST_MIRROR%/debian}/debian-security"
    SEC_MIRROR="http://deb.debian.org/debian-security"
    SEC_LIST=("$SEC_CANDIDATE" "http://deb.debian.org/debian-security" "http://ftp.nl.debian.org/debian-security" "http://ftp.de.debian.org/debian-security")
    if [ "$ANDROID_TZ" == "Asia/Tehran" ]; then
        SEC_LIST=("$SEC_CANDIDATE" "http://mirror.arvancloud.ir/debian-security" "http://ftp.nl.debian.org/debian-security" "http://ftp.de.debian.org/debian-security" "http://deb.debian.org/debian-security")
    fi
    for sm in "${SEC_LIST[@]}"; do
        scode=$(curl -4 -s -o /dev/null --max-time 3 -w "%{http_code}" "$sm/dists/trixie-security/InRelease" 2>/dev/null || echo "000")
        if [ "$scode" = "200" ]; then
            SEC_MIRROR="$sm"
            break
        fi
    done
    echo -e "Security mirror:       ${C_GREEN}${SEC_MIRROR}${C_RESET}"
    proot-distro login --shared-tmp debian -- /bin/bash -s "$BEST_MIRROR" "$SEC_MIRROR" << 'MIREOF'
BEST_MIRROR="$1"
SEC_MIRROR="$2"
CODENAME=$(. /etc/os-release 2>/dev/null && echo "${VERSION_CODENAME:-trixie}" || echo "trixie")
KEYRING="/usr/share/keyrings/debian-archive-keyring.pgp"
[ -f "$KEYRING" ] || KEYRING="/usr/share/keyrings/debian-archive-keyring.gpg"
if [ -f /etc/apt/sources.list.d/debian.sources ] && [ -f "$KEYRING" ]; then
    cat << SRCEOF > /etc/apt/sources.list.d/debian.sources
Types: deb
URIs: ${BEST_MIRROR}
Suites: ${CODENAME} ${CODENAME}-updates
Components: main
Signed-By: ${KEYRING}

Types: deb
URIs: ${SEC_MIRROR}
Suites: ${CODENAME}-security
Components: main
Signed-By: ${KEYRING}
SRCEOF
elif [ -f /etc/apt/sources.list ]; then
    sed -i "s|http://deb.debian.org/debian|${BEST_MIRROR}|g" /etc/apt/sources.list
fi
MIREOF
fi

# Build ONE combined package list to minimize slow PRoot dpkg trigger passes
CORE_APPS="sudo nano adduser tzdata ca-certificates curl wget dbus-x11 apt-transport-https gpg jq mesa-utils vulkan-tools alsa-utils cabextract x11-xserver-utils xclip zenity file xdg-utils fonts-noto-core fonts-dejavu fonts-liberation fontconfig pulseaudio pavucontrol mousepad arc-theme at-spi2-core"
if [ "$DE_CHOICE" == "1" ]; then
    CORE_APPS="$CORE_APPS xfce4 xfce4-terminal xfce4-whiskermenu-plugin xfce4-taskmanager elementary-xfce-icon-theme"
    START_CMD="xfce4-session"
elif [ "$DE_CHOICE" == "2" ]; then
    CORE_APPS="$CORE_APPS lxqt-core openbox lxterminal pcmanfm-qt papirus-icon-theme"
    START_CMD="startlxqt"
elif [ "$DE_CHOICE" == "3" ]; then
    CORE_APPS="$CORE_APPS i3-wm i3status dmenu xterm"
    START_CMD="i3"
fi

if [ "$TOUCH_CHOICE" == "1" ]; then CORE_APPS="$CORE_APPS onboard"; fi
if [ "$BROW_CHOICE" == "1" ] || [ "$BROW_CHOICE" == "3" ]; then CORE_APPS="$CORE_APPS firefox-esr"; fi
if [ "$BROW_CHOICE" == "2" ] || [ "$BROW_CHOICE" == "3" ]; then CORE_APPS="$CORE_APPS chromium"; fi
if $WANT_VNC; then CORE_APPS="$CORE_APPS tigervnc-standalone-server"; fi
if $WANT_X11 && [ "$HW_CHOICE" == "1" ] && { [ "$HOST_ARCH" == "aarch64" ] || [ "$HOST_ARCH" == "arm64" ]; }; then
    CORE_APPS="$CORE_APPS libegl-mesa0 libgbm1 libgl1-mesa-dri libglx-mesa0 mesa-libgallium libvulkan1"
fi
if [[ "$IDE_CHOICES" =~ "1" ]]; then
    CORE_APPS="$CORE_APPS libnss3 libsecret-1-0 libx11-xcb1 libgbm1 libasound2t64"
fi
if [ "$DEV_CHOICE" == "1" ]; then
    CORE_APPS="$CORE_APPS git build-essential python3 python3-pip python3-venv nodejs npm golang"
fi

echo "--> Updating package index & installing Desktop + Core Apps in a single fast pass..."
run_in_debian "export DEBIAN_FRONTEND=noninteractive && apt-get update && { apt-get install -y --no-install-recommends $CORE_APPS || apt-get install -y $CORE_APPS; }"
run_in_debian "export DEBIAN_FRONTEND=noninteractive && apt-get install -y --no-install-recommends fonts-vazirmatn fonts-noto-color-emoji > /dev/null 2>&1 || true"

echo "--> Setting timezone ($ANDROID_TZ)..."
run_in_debian "if [ -f \"/usr/share/zoneinfo/$ANDROID_TZ\" ]; then ln -fs \"/usr/share/zoneinfo/$ANDROID_TZ\" /etc/localtime; else ln -fs /usr/share/zoneinfo/UTC /etc/localtime; fi && dpkg-reconfigure --frontend noninteractive tzdata"

echo "--> Creating / configuring user '$NEW_USER'..."
run_in_debian "id -u \"$NEW_USER\" >/dev/null 2>&1 || adduser --disabled-password --gecos \"\" \"$NEW_USER\""
printf '%s:%s\n' "$NEW_USER" "$NEW_PASS" | run_in_debian "chpasswd"
run_in_debian "usermod -aG sudo \"$NEW_USER\" || adduser \"$NEW_USER\" sudo"
run_in_debian "mkdir -p /etc/sudoers.d && printf '%s ALL=(ALL:ALL) ALL\n' \"$NEW_USER\" > \"/etc/sudoers.d/$NEW_USER\" && chmod 0440 \"/etc/sudoers.d/$NEW_USER\""

# --- Install Native Adreno KGSL (Freedreno + Turnip) Mesa Drivers inside Debian ---
if $WANT_X11 && [ "$HW_CHOICE" == "1" ] && { [ "$HOST_ARCH" == "aarch64" ] || [ "$HOST_ARCH" == "arm64" ]; }; then
    echo -e "\n${C_BLUE}--> Installing Native Adreno GPU Drivers (Freedreno + Turnip KGSL for Adreno 6xx/7xx/8xx)...${C_RESET}"

    cat << 'EOF' | run_in_debian "cat > /usr/local/bin/update-gpu-drivers"
#!/bin/bash
set -e
if [ "$EUID" -ne 0 ]; then SUDO="sudo"; else SUDO=""; fi
CODENAME=$(. /etc/os-release 2>/dev/null && echo "${VERSION_CODENAME:-trixie}" || echo "trixie")
if [ "$CODENAME" != "trixie" ]; then
    SUFFIX="debian_testing_arm64.tar.gz"
else
    SUFFIX="debian_trixie_arm64.tar.gz"
fi
FALLBACK_URL="https://github.com/lfdevs/mesa-for-android-container/releases/download/mesa-27.0.0-devel-20261129-r1/mesa-for-android-container_27.0.0-devel-20261129-r1_${SUFFIX}"

echo "Checking latest Mesa Freedreno/Turnip KGSL driver ($SUFFIX)..."
MESA_URL=$(curl -fsSL --max-time 20 -A "Mozilla/5.0" "https://api.github.com/repos/lfdevs/mesa-for-android-container/releases/latest" 2>/dev/null \
    | grep -oE "https://github\.com/lfdevs/mesa-for-android-container/releases/download/[^\"' <>]+${SUFFIX}" | head -n 1 || true)

if [ -z "$MESA_URL" ]; then
    echo "Using verified fallback driver build..."
    MESA_URL="$FALLBACK_URL"
fi

echo "Downloading: $MESA_URL"
curl -fL --progress-bar "$MESA_URL" -o /tmp/mesa-kgsl.tar.gz
echo "Extracting Adreno KGSL Mesa drivers..."
$SUDO tar -xzf /tmp/mesa-kgsl.tar.gz -C /
rm -f /tmp/mesa-kgsl.tar.gz
$SUDO ldconfig
# Prevent apt upgrade from overwriting custom KGSL Mesa drivers
$SUDO apt-mark hold libegl-mesa0 libgbm1 libgl1-mesa-dri libglx-mesa0 mesa-libgallium mesa-vulkan-drivers >/dev/null 2>&1 || true
echo "Native Adreno KGSL (Freedreno + Turnip) drivers installed successfully!"
EOF
    run_in_debian "chmod +x /usr/local/bin/update-gpu-drivers"
    run_in_debian "/usr/local/bin/update-gpu-drivers" || echo -e "${C_YELLOW}Warning: Could not download Adreno KGSL driver right now; VirGL fallback will be used. You can retry later with 'update-gpu-drivers'.${C_RESET}"

    # Convenience wrapper for launching specific OpenGL apps via Zink-over-Turnip
    cat << 'EOF' | run_in_debian "cat > /usr/local/bin/gpu-zink"
#!/bin/bash
exec env MESA_LOADER_DRIVER_OVERRIDE=zink GALLIUM_DRIVER=zink TU_DEBUG=noconform "$@"
EOF
    run_in_debian "chmod +x /usr/local/bin/gpu-zink"
fi

# --- [5] Touch Optimizations & Magic Desktop ---
echo -e "\n${C_BLUE}>>> [5/8] Configuring Touch UI & Android Integration...${C_RESET}"
run_as_user "mkdir -p ~/Desktop ~/.config/autostart"

echo "--> Creating Android Magic Folders..."
run_as_user "rm -f ~/Desktop/Android_Downloads ~/Desktop/Android_Photos ~/Desktop/Android_Documents ~/Desktop/Android_Root"
run_as_user "ln -sf /sdcard/Download ~/Desktop/Downloads || true"
run_as_user "ln -sf /sdcard/DCIM ~/Desktop/Photos || true"
run_as_user "ln -sf /sdcard/Documents ~/Desktop/Documents || true"
run_as_user "ln -sf /sdcard ~/Desktop/Android || true"

if [ "$DE_CHOICE" == "1" ]; then
    run_as_user "mkdir -p ~/.config/xfce4/xfconf/xfce-perchannel-xml"
    cat << 'EOF' | run_as_user "cat > ~/.config/xfce4/xfconf/xfce-perchannel-xml/xfwm4.xml"
<?xml version="1.1" encoding="UTF-8"?>
<channel name="xfwm4" version="1.0">
  <property name="general" type="empty">
    <property name="theme" type="string" value="Default-xhdpi"/>
    <property name="vblank_mode" type="string" value="off"/>
    <property name="use_compositing" type="bool" value="false"/>
  </property>
</channel>
EOF
    cat << 'EOF' | run_as_user "cat > ~/.config/autostart/theme.desktop"
[Desktop Entry]
Type=Application
Name=Apply Theme
Exec=sh -c 'sleep 2; xfconf-query -c xsettings -p /Net/ThemeName -s "Arc-Lighter" --create -t string; xfconf-query -c xsettings -p /Net/IconThemeName -s "elementary-xfce" --create -t string; xfconf-query -c xfwm4 -p /general/theme -s "Default-xhdpi" --create -t string; xfconf-query -c xfwm4 -p /general/vblank_mode -s "off" --create -t string; xfconf-query -c xfwm4 -p /general/use_compositing -s false --create -t bool; xfconf-query -c xfce4-panel -p /panels/dark-mode -s false --create -t bool'
Hidden=false
NoDisplay=false
X-GNOME-Autostart-enabled=true
EOF
fi

if [ "$TOUCH_CHOICE" == "1" ]; then
    echo "--> Applying Tablet 2x HiDPI Scaling..."
    run_as_user "printf 'Xft.dpi: 192\n' > ~/.Xresources"
    if [ "$DE_CHOICE" == "1" ]; then
        cat << 'EOF' | run_as_user "cat > ~/.config/autostart/touchui.desktop"
[Desktop Entry]
Type=Application
Name=Touch UI
Exec=sh -c 'sleep 2; xfconf-query -c xsettings -p /Gdk/WindowScalingFactor -s 2 --create -t int; xfconf-query -c xsettings -p /Xft/DPI -s 104 --create -t int; xfconf-query -c xfce4-desktop -p /desktop-icons/icon-size -s 52 --create -t uint; xfconf-query -c xfce4-panel -p /panels/panel-1/size -s 28 --create -t uint; xfconf-query -c xfce4-panel -p /panels/panel-2/size -s 40 --create -t uint'
Hidden=false
NoDisplay=false
X-GNOME-Autostart-enabled=true
EOF
    else
        cat << 'EOF' | run_as_user "cat > ~/.config/autostart/touchui.desktop"
[Desktop Entry]
Type=Application
Name=Touch UI
Exec=sh -c 'xrdb -merge "$HOME/.Xresources" 2>/dev/null || true'
Hidden=false
NoDisplay=false
X-GNOME-Autostart-enabled=true
EOF
    fi
fi

if [ "$BROW_CHOICE" == "2" ] || [ "$BROW_CHOICE" == "3" ]; then
    echo "--> Configuring Hardware Accelerated Chromium..."
    cat << 'EOF' | run_in_debian "cat > /usr/local/bin/chromium-hw"
#!/bin/bash
if [ "$GALLIUM_DRIVER" = "llvmpipe" ] || [ "$MESA_LOADER_DRIVER_OVERRIDE" = "llvmpipe" ]; then
    exec /usr/bin/chromium --no-sandbox --disable-gpu "$@"
else
    exec /usr/bin/chromium --no-sandbox --enable-gpu-rasterization --enable-zero-copy --ignore-gpu-blocklist --enable-features=Vulkan "$@"
fi
EOF
    run_in_debian "chmod +x /usr/local/bin/chromium-hw"
    run_in_debian "if [ -f /usr/share/applications/chromium.desktop ]; then sed -i 's|Exec=/usr/bin/chromium|Exec=/usr/local/bin/chromium-hw|g' /usr/share/applications/chromium.desktop; fi"
fi

echo "--> Installing Debian Software Center (GUI)..."
cat << 'EOF' | run_as_user "cat > ~/Desktop/Software_Center.desktop"
[Desktop Entry]
Version=1.0
Type=Application
Name=Software Center
Comment=Install Linux applications visually
Exec=sh -c 'CHOICES=$(zenity --list --checklist --title="Software Center" --text="Select apps to install:" --print-column=3 --column="Install" --column="App Name" --column="Package" FALSE "LibreOffice Suite" "libreoffice libreoffice-gtk3" FALSE "Syncthing (PC-Tablet Live Sync)" "syncthing" FALSE "GitHub CLI (gh)" "gh" FALSE "VLC Media Player" "vlc" FALSE "GIMP (Image Editor)" "gimp" FALSE "Kdenlive (Video Editor)" "kdenlive" FALSE "Telegram Desktop" "telegram-desktop" FALSE "Blender (3D Modeling)" "blender" FALSE "OBS Studio" "obs-studio" FALSE "Inkscape (Vector)" "inkscape" FALSE "Transmission (Torrent)" "transmission" FALSE "Geany (Text Editor)" "geany" FALSE "Audacity (Audio)" "audacity" --separator=" "); if [ -n "$CHOICES" ]; then PASS=$(zenity --password --title="Authentication Required" --text="Enter your sudo password to install software:"); if [ -n "$PASS" ]; then if printf "%s\n" "$PASS" | sudo -S -v 2>/dev/null; then RC_FILE=$(mktemp); (echo "# Updating package list..."; sudo apt-get update && echo "# Installing selected apps..." && sudo DEBIAN_FRONTEND=noninteractive apt-get install -y $CHOICES; echo $? > "$RC_FILE") | zenity --progress --title="Installing Software" --text="Please wait..." --pulsate --auto-close; RC=$(cat "$RC_FILE" 2>/dev/null || echo 1); rm -f "$RC_FILE"; if [ "$RC" = "0" ]; then zenity --info --text="Installation Complete!"; else zenity --error --text="Installation failed (code $RC). Check internet or run apt in terminal."; fi; else zenity --error --text="Incorrect sudo password."; fi; fi; fi'
Icon=system-software-install
Terminal=false
Categories=Utility;
EOF
run_as_user "chmod +x ~/Desktop/Software_Center.desktop"

# --- [6] Add-ons (IDEs, CLI Agents, Box64/Wine, Dev Tools) ---
echo -e "\n${C_BLUE}>>> [6/8] Installing Selected Add-ons...${C_RESET}"

if [ "$DEV_CHOICE" == "1" ]; then
    echo "--> Installing Rust toolchain (rustup)..."
    run_as_user "curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y" || true
fi

# Install Graphical AI IDEs
if [[ "$IDE_CHOICES" =~ "1" ]]; then
    echo "--> Installing Google Antigravity 2.0 (Auto-Latest)..."
    run_in_debian "mkdir -p /opt/antigravity /usr/local/bin /usr/share/applications"

    if [ "$HOST_ARCH" == "aarch64" ] || [ "$HOST_ARCH" == "arm64" ]; then
        AG_TARGET_ARCH="linux-arm"
    else
        AG_TARGET_ARCH="linux-x64"
    fi
    AG_FALLBACK_URL="https://storage.googleapis.com/antigravity-public/antigravity-hub/2.39.0-6460267027103744/${AG_TARGET_ARCH}/Antigravity.tar.gz"

    proot-distro login debian --shared-tmp -- /bin/bash -s "$AG_TARGET_ARCH" "$AG_FALLBACK_URL" << 'AGEOF'
TARGET_ARCH="$1"
FALLBACK_URL="$2"
if [ -x /opt/antigravity/antigravity ] || [ -x /opt/antigravity/Antigravity ]; then
    echo "Antigravity is already installed in /opt/antigravity (run 'update-antigravity' anytime to upgrade)."
else
    DOWNLOAD_URL=$(curl -fsSL --max-time 15 -A "Mozilla/5.0" "https://antigravity.google/download" 2>/dev/null | grep -oE "https://storage\.googleapis\.com/antigravity-public/antigravity-hub/[^\"' <>]+/${TARGET_ARCH}/Antigravity\.tar\.gz" | head -n 1 || true)
    if [ -z "$DOWNLOAD_URL" ]; then
        echo "Using fallback Antigravity URL (v2.39.0)..."
        DOWNLOAD_URL="$FALLBACK_URL"
    fi
    echo "Downloading Antigravity from: $DOWNLOAD_URL"
    if curl -fL --progress-bar --max-time 300 "$DOWNLOAD_URL" -o /tmp/Antigravity.tar.gz; then
        rm -rf /opt/antigravity/*
        tar -xzf /tmp/Antigravity.tar.gz -C /opt/antigravity --strip-components=1
        rm -f /tmp/Antigravity.tar.gz
    else
        rm -f /tmp/Antigravity.tar.gz
        echo "Warning: Could not download Antigravity (network or region restriction). Connect a VPN and run 'update-antigravity' inside Debian later."
    fi
fi
AGEOF

    cat << 'EOF' | run_in_debian "cat > /usr/local/bin/antigravity"
#!/bin/bash
export ELECTRON_DISABLE_SECURITY_WARNINGS=true
BIN_PATH=""
if [ -f "/opt/antigravity/antigravity" ]; then
    BIN_PATH="/opt/antigravity/antigravity"
elif [ -f "/opt/antigravity/Antigravity" ]; then
    BIN_PATH="/opt/antigravity/Antigravity"
else
    BIN_PATH=$(find /opt/antigravity -maxdepth 2 -type f -executable | head -n 1)
fi

if [ -n "$BIN_PATH" ]; then
    exec "$BIN_PATH" --no-sandbox --password-store=basic --force-color-profile=srgb --enable-font-antialiasing "$@"
else
    echo "Error: Antigravity binary not found in /opt/antigravity"
    exit 1
fi
EOF
    run_in_debian "chmod +x /usr/local/bin/antigravity"

    proot-distro login debian --shared-tmp -- /bin/bash -s << 'DESKEOF_WRAP'
ICON_PATH="/opt/antigravity/resources/app/resources/linux/code.png"
if [ ! -f "$ICON_PATH" ]; then
    FOUND_ICON=$(find /opt/antigravity -maxdepth 5 -type f \( -name "antigravity.png" -o -name "code.png" -o -name "icon.ico" -o -name "*.png" \) | head -n 1 || true)
    if [ -n "$FOUND_ICON" ]; then
        ICON_PATH="$FOUND_ICON"
    else
        ICON_PATH="utilities-terminal"
    fi
fi
cat << DESKEOF > /usr/share/applications/antigravity.desktop
[Desktop Entry]
Version=1.0
Type=Application
Name=Antigravity
Comment=Google Antigravity 2.0 AI Agent Platform & Canvas
Exec=/usr/local/bin/antigravity %F
Icon=$ICON_PATH
Categories=Development;IDE;
Terminal=false
StartupNotify=true
DESKEOF
chmod +x /usr/share/applications/antigravity.desktop
DESKEOF_WRAP
    run_as_user "cp /usr/share/applications/antigravity.desktop ~/Desktop/Antigravity_2.0.desktop && chmod +x ~/Desktop/Antigravity_2.0.desktop"

    # Install one-command updater & conversation sync helpers
    cat << 'EOF' | run_in_debian "cat > /usr/local/bin/update-antigravity"
#!/bin/bash
set -e
if [ "$EUID" -ne 0 ]; then SUDO="sudo"; else SUDO=""; fi
ARCH=$(uname -m)
if [ "$ARCH" == "aarch64" ] || [ "$ARCH" == "arm64" ]; then
    TARGET_ARCH="linux-arm"
else
    TARGET_ARCH="linux-x64"
fi
echo "Checking for latest Google Antigravity release ($TARGET_ARCH)..."
DOWNLOAD_URL=$(curl -fsSL --max-time 15 -A "Mozilla/5.0" "https://antigravity.google/download" 2>/dev/null | grep -oE "https://storage\.googleapis\.com/antigravity-public/antigravity-hub/[^\"' <>]+/${TARGET_ARCH}/Antigravity\.tar\.gz" | head -n 1 || true)
if [ -z "$DOWNLOAD_URL" ]; then
    echo "Error: Could not fetch the latest download URL from antigravity.google/download."
    exit 1
fi
VERSION_STR=$(echo "$DOWNLOAD_URL" | grep -oE "antigravity-hub/[^/]+" | cut -d'/' -f2 || echo "latest")
echo "Updating to version: $VERSION_STR"
$SUDO mkdir -p /opt/antigravity
$SUDO rm -rf /opt/antigravity/*
curl -fL --progress-bar "$DOWNLOAD_URL" | $SUDO tar -xz -C /opt/antigravity --strip-components=1
curl -fsSL https://antigravity.google/cli/install.sh | bash > /dev/null 2>&1 || true
echo "Antigravity updated successfully to $VERSION_STR!"
EOF
    run_in_debian "chmod +x /usr/local/bin/update-antigravity"

    cat << 'EOF' | run_in_debian "cat > /usr/local/bin/sync-antigravity"
#!/bin/bash
echo "=== Antigravity Conversation Sync Helper ==="
if [ -d "/sdcard/Download/.gemini" ]; then
    echo "Found .gemini folder in Android Downloads! Syncing..."
    mkdir -p "$HOME/.gemini"
    cp -rf /sdcard/Download/.gemini/* "$HOME/.gemini/"
    echo "SUCCESS: Conversations and history imported!"
elif [ -d "/sdcard/Download/brain" ]; then
    echo "Found brain folder in Android Downloads! Syncing..."
    mkdir -p "$HOME/.gemini/antigravity/brain"
    cp -rf /sdcard/Download/brain/* "$HOME/.gemini/antigravity/brain/"
    echo "SUCCESS: Conversations imported!"
else
    echo "No .gemini or brain folder found in /sdcard/Download."
fi
EOF
    run_in_debian "chmod +x /usr/local/bin/sync-antigravity"
fi

if [[ "$IDE_CHOICES" =~ "2" ]]; then
    echo "--> Installing Cursor IDE..."
    run_in_debian "mkdir -p /etc/apt/keyrings"
    run_in_debian "curl -fsSL https://downloads.cursor.com/keys/anysphere.asc | gpg --dearmor --yes -o /etc/apt/keyrings/cursor.gpg"
    run_in_debian "echo 'deb [arch=amd64,arm64 signed-by=/etc/apt/keyrings/cursor.gpg] https://downloads.cursor.com/aptrepo stable main' > /etc/apt/sources.list.d/cursor.list"
    run_in_debian "apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y cursor || true"
fi

if [[ "$IDE_CHOICES" =~ "3" ]]; then
    echo "--> Installing Visual Studio Code..."
    run_in_debian "mkdir -p /usr/share/keyrings"
    run_in_debian "curl -fSsL https://packages.microsoft.com/keys/microsoft.asc | gpg --dearmor --yes -o /usr/share/keyrings/vscode.gpg"
    run_in_debian "echo 'deb [arch=amd64,arm64,armhf signed-by=/usr/share/keyrings/vscode.gpg] https://packages.microsoft.com/repos/vscode stable main' > /etc/apt/sources.list.d/vscode.list"
    run_in_debian "apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y code || true"
fi

if [[ "$IDE_CHOICES" =~ "4" ]]; then
    echo "--> Installing Reasonix Desktop..."
    if [ "$HOST_ARCH" == "aarch64" ] || [ "$HOST_ARCH" == "arm64" ]; then
        RX_ASSET="reasonix-linux-arm64.tar.gz"
    else
        RX_ASSET="reasonix-linux-amd64.tar.gz"
    fi
    proot-distro login debian --shared-tmp -- /bin/bash -s "$RX_ASSET" << 'RXEOF'
RX_ASSET="$1"
URL=$(curl -fsSL --max-time 15 -A "Mozilla/5.0" "https://api.github.com/repos/esengine/DeepSeek-Reasonix/releases/latest" 2>/dev/null | grep -oE "https://[^\"]+${RX_ASSET}" | head -n 1 || true)
if [ -n "$URL" ]; then
    mkdir -p /opt/reasonix /usr/share/applications
    rm -rf /opt/reasonix/*
    curl -fL --progress-bar "$URL" -o /tmp/reasonix.tar.gz
    tar -xzf /tmp/reasonix.tar.gz -C /opt/reasonix
    rm -f /tmp/reasonix.tar.gz
    BIN=$(find /opt/reasonix -type f -executable -name 'reasonix*' | head -n 1 || true)
    if [ -n "$BIN" ]; then
        printf '#!/bin/bash\nexec "%s" --no-sandbox "$@"\n' "$BIN" > /usr/local/bin/reasonix
        chmod +x /usr/local/bin/reasonix
        cat << DESKEOF > /usr/share/applications/reasonix.desktop
[Desktop Entry]
Version=1.0
Type=Application
Name=Reasonix Desktop
Exec=/usr/local/bin/reasonix %F
Icon=text-editor
Categories=Development;IDE;
Terminal=false
StartupNotify=true
DESKEOF
        chmod +x /usr/share/applications/reasonix.desktop
    fi
else
    echo "Warning: Could not find Reasonix release asset (${RX_ASSET}). Skipping."
fi
RXEOF
    run_as_user "if [ -f /usr/share/applications/reasonix.desktop ]; then cp /usr/share/applications/reasonix.desktop ~/Desktop/Reasonix_Desktop.desktop && chmod +x ~/Desktop/Reasonix_Desktop.desktop; fi"
fi

# Install Terminal AI Agents
if [[ "$CLI_CHOICES" =~ "1" ]]; then
    echo "--> Installing Official Google Antigravity CLI (agy)..."
    run_as_user "curl -fsSL https://antigravity.google/cli/install.sh | bash" || true
    run_in_debian "if [ -f \"/home/$NEW_USER/.local/bin/agy\" ] && [ ! -f /usr/local/bin/agy ]; then ln -sf \"/home/$NEW_USER/.local/bin/agy\" /usr/local/bin/agy; fi"
fi
if [[ "$CLI_CHOICES" =~ "2" ]]; then
    echo "--> Installing Aider CLI..."
    run_in_debian "DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends python3 python3-pip python3-venv pipx"
    run_as_user "pipx install aider-chat && pipx ensurepath" || true
fi
if [[ "$CLI_CHOICES" =~ "3" ]]; then
    echo "--> Installing Reasonix CLI..."
    run_in_debian "DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends nodejs npm"
    run_in_debian "npm install -g @esengine/reasonix || npm install -g reasonix || true"
fi

if [ "$GAMING_CHOICE" == "1" ]; then
    echo "--> Installing Windows Emulation (Box64 + Wine WoW64 + Winetricks)..."
    # Pure ARM64 Box64 (works on both ARMv8 and ARMv9 CPUs like Snapdragon 7+ Gen 3 / 8 Gen 3 without armhf bloat)
    if [ "$HOST_ARCH" == "aarch64" ] || [ "$HOST_ARCH" == "arm64" ]; then
        run_in_debian "wget -qO- https://ryanfortner.github.io/box64-debs/KEY.gpg | gpg --dearmor --yes -o /etc/apt/trusted.gpg.d/box64-debs-archive-keyring.gpg || true"
        run_in_debian "echo 'deb [arch=arm64 signed-by=/etc/apt/trusted.gpg.d/box64-debs-archive-keyring.gpg] https://ryanfortner.github.io/box64-debs/debian ./' > /etc/apt/sources.list.d/box64.list"
        run_in_debian "apt-get update || true"
        run_in_debian "DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends box64-android wine wine64 winetricks p7zip-full fonts-wine || DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends box64 wine winetricks p7zip-full fonts-wine || DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends box64-generic-arm wine winetricks p7zip-full fonts-wine || true"
    else
        run_in_debian "DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends wine winetricks p7zip-full fonts-wine || true"
    fi

    cat << 'EOF' | run_in_debian "cat > /usr/local/bin/install-windows-graphics"
#!/bin/bash
set -e
echo "Initializing wine prefix and installing .NET (Mono) and HTML (Gecko) engines..."
wineboot -u
sleep 5
echo "Installing DirectX translation layers (DXVK, VKD3D, D8VK)..."
winetricks -q dxvk vkd3d d8vk
echo "=========================================================="
echo "SUCCESS! Your Windows graphics layer is fully upgraded."
echo "=========================================================="
EOF
    run_in_debian "chmod +x /usr/local/bin/install-windows-graphics"

    echo "--> Configuring EXE Double-Click & Zenity GUI Launchers..."
    run_as_user "mkdir -p ~/.local/share/applications"
    cat << 'EOF' | run_as_user "cat > ~/.local/share/applications/wine.desktop"
[Desktop Entry]
Type=Application
Name=Wine Windows Program Loader
Exec=wine start /unix %f
MimeType=application/x-ms-dos-executable;application/x-msi;application/x-msdownload;
Icon=wine
NoDisplay=true
EOF
    run_as_user "xdg-mime default wine.desktop application/x-ms-dos-executable application/x-msi application/x-msdownload || true"

    cat << 'EOF' | run_as_user "cat > ~/Desktop/Run_Windows_App.desktop"
[Desktop Entry]
Version=1.0
Type=Application
Name=Run Windows App
Comment=Select and run an .exe file visually
Exec=sh -c 'FILE=$(zenity --file-selection --title="Select a Windows Installer or App (.exe)" --file-filter="Executables (exe msi) | *.exe *.msi" --file-filter="All files | *"); if [ -n "$FILE" ]; then wine start /unix "$FILE"; fi'
Icon=wine
Terminal=false
Categories=Utility;
EOF
    run_as_user "chmod +x ~/Desktop/Run_Windows_App.desktop"

    cat << 'EOF' | run_as_user "cat > ~/Desktop/Prepare_MS_Office.desktop"
[Desktop Entry]
Version=1.0
Type=Application
Name=Prepare MS Office
Comment=Install dependencies for Microsoft Office (Wine)
Exec=sh -c 'zenity --info --text="Preparing Wine for MS Office. This may take a few minutes. Please wait for the success message." && winetricks -q corefonts tahoma msxml6 riched20 gdiplus && zenity --info --text="Success! You can now use the Run Windows App tool to install Office."'
Icon=wine
Terminal=false
Categories=Utility;
EOF
    run_as_user "chmod +x ~/Desktop/Prepare_MS_Office.desktop"

    cat << 'EOF' | run_as_user "cat > ~/Desktop/Universal_Windows_Libraries.desktop"
[Desktop Entry]
Version=1.0
Type=Application
Name=Install Universal Windows Libraries
Comment=Installs Visual C++ and DirectX compilers for full game compatibility
Exec=sh -c 'zenity --info --text="Installing Universal Windows Libraries (Visual C++, DX Compilers). This might take a few minutes..." && winetricks -q vcrun2010 vcrun2013 vcrun2015 d3dcompiler_43 d3dcompiler_47 xact && zenity --info --text="Success! Your system is now ready for heavy Windows apps and games."'
Icon=wine
Terminal=false
Categories=Utility;
EOF
    run_as_user "chmod +x ~/Desktop/Universal_Windows_Libraries.desktop"
fi

echo "--> Configuring GPU Diagnostics (gpu-test)..."
cat << 'EOF' | run_in_debian "cat > /usr/local/bin/gpu-test"
#!/bin/bash
echo -e "\033[1;36m=== GPU Driver Environment ===\033[0m"
echo "MESA_LOADER_DRIVER_OVERRIDE: ${MESA_LOADER_DRIVER_OVERRIDE:-<unset>}"
echo "GALLIUM_DRIVER:              ${GALLIUM_DRIVER:-<unset>}"
if [ -r /dev/kgsl-3d0 ]; then
    echo -e "KGSL Device (/dev/kgsl-3d0): \033[1;32mAccessible (Snapdragon Adreno)\033[0m"
else
    echo -e "KGSL Device (/dev/kgsl-3d0): \033[1;33mNot available\033[0m"
fi

echo -e "\n\033[1;36m=== Vulkan Information ===\033[0m"
VK_OUT=$(vulkaninfo --summary 2>/dev/null | grep -iE "deviceName|driverName|driverInfo" || true)
if [ -z "$VK_OUT" ]; then
    VK_OUT=$(env -u DISPLAY vulkaninfo --summary 2>/dev/null | grep -iE "deviceName|driverName|driverInfo" || true)
fi
if [ -n "$VK_OUT" ]; then
    echo "$VK_OUT"
else
    echo "Vulkan not available."
fi

echo -e "\n\033[1;36m=== OpenGL Information ===\033[0m"
GL_RENDERER=$(glxinfo -B 2>/dev/null | grep -iE "OpenGL vendor|OpenGL renderer|OpenGL version|Accelerated" || true)
if [ -z "$GL_RENDERER" ]; then
    GL_RENDERER=$(eglinfo -B 2>/dev/null | grep -iE "OpenGL core profile (vendor|renderer|version)|OpenGL ES profile version" | head -n 4 || true)
fi
if [ -n "$GL_RENDERER" ]; then
    echo "$GL_RENDERER"
    if echo "$GL_RENDERER" | grep -qi "llvmpipe"; then
        echo -e "\nStatus: \033[1;33mSoftware Rendering (llvmpipe)\033[0m"
    else
        echo -e "\nStatus: \033[1;32mHardware GPU Acceleration ACTIVE!\033[0m"
    fi
else
    echo "OpenGL not available (start Termux-X11 with 'start-x11' first)."
fi
EOF
run_in_debian "chmod +x /usr/local/bin/gpu-test"

echo "--> Installing Smart User Backup & Ultimate Control Center GUI..."
cat << 'EOF' | run_in_debian "cat > /usr/local/bin/backup-home"
#!/bin/bash
set -e
STAMP=$(date +%Y%m%d-%H%M%S)
USER_NAME=$(whoami)
if [ -d /sdcard/Download ] && [ -w /sdcard/Download ]; then
    OUT_DIR="/sdcard/Download/Debian_Backups"
else
    OUT_DIR="$HOME/Debian_Backups"
fi
mkdir -p "$OUT_DIR"
OUT_FILE="$OUT_DIR/home-${USER_NAME}-${STAMP}.tar.gz"
echo "Creating quick user backup (projects, Antigravity login/chats, configs)..."
tar --exclude='.cache' --exclude='.local/share/Trash' --exclude='Debian_Backups' -czf "$OUT_FILE" -C "$HOME" .
SIZE=$(du -h "$OUT_FILE" | awk '{print $1}')
echo "SUCCESS: Backup saved to $OUT_FILE ($SIZE)"
EOF
run_in_debian "chmod +x /usr/local/bin/backup-home"

cat << 'EOF' | run_in_debian "cat > /usr/local/bin/restore-home"
#!/bin/bash
set -e
FILE="$1"
if [ -z "$FILE" ]; then
    FILE=$(ls -1t /sdcard/Download/Debian_Backups/home-*.tar.gz "$HOME/Debian_Backups"/home-*.tar.gz 2>/dev/null | head -n 1 || true)
fi
if [ -z "$FILE" ] || [ ! -f "$FILE" ]; then
    echo "Error: No home backup archive found. Pass a .tar.gz path or run 'backup-home' first."
    exit 1
fi
echo "Restoring user home backup from: $FILE"
tar -xzf "$FILE" -C "$HOME"
echo "SUCCESS: User files, Antigravity settings, and chats restored!"
EOF
run_in_debian "chmod +x /usr/local/bin/restore-home"

cat << 'EOF' | run_in_debian "cat > /usr/local/bin/toggle-display-mode"
#!/bin/bash
CUR_SCALE=$(xfconf-query -c xsettings -p /Gdk/WindowScalingFactor 2>/dev/null || echo "")
if [ -z "$CUR_SCALE" ]; then
    CUR_DPI=$(grep -oE '[0-9]+' "$HOME/.Xresources" 2>/dev/null | head -n 1 || echo "96")
    [ "${CUR_DPI:-96}" -ge 140 ] 2>/dev/null && CUR_SCALE=2 || CUR_SCALE=1
fi
if [ "${CUR_SCALE:-1}" -ge 2 ] 2>/dev/null; then
    NEW_SCALE=1
    NEW_DPI=96
    NEW_XRES=96
    NEW_ICON=48
    MODE_NAME="Desktop / External Monitor Mode (1x, DPI 96, Onboard hidden)"
    pkill -x onboard 2>/dev/null || true
else
    NEW_SCALE=2
    NEW_DPI=104
    NEW_XRES=192
    NEW_ICON=52
    MODE_NAME="Tablet Touch Mode (2x HiDPI + Onboard keyboard)"
    (onboard >/dev/null 2>&1 &) || true
fi
printf 'Xft.dpi: %s\n' "$NEW_XRES" > "$HOME/.Xresources"
xrdb -merge "$HOME/.Xresources" 2>/dev/null || true
xfconf-query -c xsettings -p /Gdk/WindowScalingFactor -s "$NEW_SCALE" --create -t int 2>/dev/null || true
xfconf-query -c xsettings -p /Xft/DPI -s "$NEW_DPI" --create -t int 2>/dev/null || true
xfconf-query -c xfce4-desktop -p /desktop-icons/icon-size -s "$NEW_ICON" --create -t uint 2>/dev/null || true
echo "Switched to: $MODE_NAME"
EOF
run_in_debian "chmod +x /usr/local/bin/toggle-display-mode"

cat << 'EOF' | run_in_debian "cat > /usr/local/bin/ultimate-control"
#!/bin/bash
ACTION=$(zenity --list --title="Ultimate OS Control Center" --text="Select an action:" --width=480 --height=380 \
    --column="ID" --column="Action" --hide-column=1 \
    "gpu" "Check GPU Acceleration (gpu-test)" \
    "dpi" "Toggle Tablet (DPI 144) / Desktop (DPI 96) Mode" \
    "ag" "Update Google Antigravity 2.0 & CLI" \
    "drv" "Update Native Adreno GPU Drivers" \
    "bkp" "Quick Backup Home, Projects & Antigravity" \
    "sync" "Sync PC Antigravity Chats (/sdcard/Download)" \
    "clean" "Clean System Caches (Free Storage)" 2>/dev/null || true)

case "$ACTION" in
    gpu)
        OUT=$(gpu-test | sed 's/\x1b\[[0-9;]*m//g')
        zenity --info --title="GPU Diagnostics" --width=460 --text="$OUT"
        ;;
    dpi)
        MSG=$(toggle-display-mode)
        zenity --info --title="Display Mode Switched" --text="$MSG"
        ;;
    ag)
        if [ -x /usr/local/bin/update-antigravity ]; then
            x-terminal-emulator -e bash -c "update-antigravity; echo; read -r -p 'Press Enter to close...'" 2>/dev/null || update-antigravity
        else
            zenity --info --text="Antigravity is not installed yet."
        fi
        ;;
    drv)
        if [ -x /usr/local/bin/update-gpu-drivers ]; then
            x-terminal-emulator -e bash -c "update-gpu-drivers; echo; read -r -p 'Press Enter to close...'" 2>/dev/null || update-gpu-drivers
        else
            zenity --info --text="Adreno KGSL updater is only installed for Snapdragon/Adreno mode."
        fi
        ;;
    bkp)
        OUT=$(backup-home 2>&1)
        zenity --info --title="Quick Home Backup" --width=460 --text="$OUT"
        ;;
    sync)
        if [ -x /usr/local/bin/sync-antigravity ]; then
            OUT=$(sync-antigravity 2>&1)
            zenity --info --title="Antigravity Sync" --width=460 --text="$OUT"
        else
            zenity --info --text="sync-antigravity is not installed."
        fi
        ;;
    clean)
        PASS=$(zenity --password --title="Clean System Cache" --text="Enter sudo password to free apt cache:" 2>/dev/null || true)
        if [ -n "$PASS" ]; then
            if printf "%s\n" "$PASS" | sudo -S -v 2>/dev/null; then
                sudo apt-get autoremove -y >/dev/null 2>&1 || true
                sudo apt-get clean
                zenity --info --text="System caches cleaned successfully!"
            else
                zenity --error --text="Incorrect sudo password."
            fi
        fi
        ;;
esac
EOF
run_in_debian "chmod +x /usr/local/bin/ultimate-control"

cat << 'EOF' | run_as_user "cat > ~/Desktop/Control_Center.desktop"
[Desktop Entry]
Version=1.0
Type=Application
Name=Control Center
Comment=GPU Test, Display Scaling, Backups & Updates
Exec=/usr/local/bin/ultimate-control
Icon=preferences-system
Terminal=false
Categories=System;Settings;
EOF
run_as_user "chmod +x ~/Desktop/Control_Center.desktop"

# Clean apt cache to keep Android storage light
echo "--> Cleaning up package caches to save storage..."
run_in_debian "apt-get autoremove -y >/dev/null 2>&1 || true; apt-get clean"

# --- [7] Configuration and Aliases ---
echo -e "\n${C_BLUE}>>> [7/8] Configuring Aliases and Power Profiles...${C_RESET}"
USER_BASHRC="/home/$NEW_USER/.bashrc"
TERMUX_BASHRC="$HOME/.bashrc"

run_as_user "grep -q 'PULSE_SERVER=127.0.0.1' \"$USER_BASHRC\" 2>/dev/null || printf '\nexport PULSE_SERVER=127.0.0.1\nexport PATH=\"\$PATH:\$HOME/.local/bin\"\n' >> \"$USER_BASHRC\""

# Create Smart Termux Backup & Restore Manager
cat << 'EOF' > "$HOME/backup-manager"
#!/bin/bash
set -e
TARGET_USER="NEW_USER_PLACEHOLDER"
if [ -d /sdcard/Download ] && [ -w /sdcard/Download ]; then
    BKP_DIR="/sdcard/Download/Debian_Backups"
else
    BKP_DIR="$HOME/Debian_Backups"
fi
mkdir -p "$BKP_DIR"
STAMP=$(date +%Y%m%d-%H%M%S)

echo -e "\n\033[1;36m=== Ultimate OS Backup & Restore Manager ===\033[0m"
echo "Backup folder: $BKP_DIR"
echo "1) Quick User Backup   (Projects, Antigravity login/chats, configs - fast & small)"
echo "2) Full OS Snapshot    (Complete Debian container backup via proot-distro)"
echo "3) Restore User Backup (Restore latest or chosen home-*.tar.gz)"
echo "4) Restore Full OS     (Restore a full debian-full-*.tar.gz snapshot)"
echo "5) List Saved Backups"
echo "0) Exit"
read -r -p "Choose [1]: " choice
choice=${choice:-1}

case "$choice" in
    1)
        proot-distro login --user "$TARGET_USER" --shared-tmp debian -- /usr/local/bin/backup-home
        ;;
    2)
        OUT="$BKP_DIR/debian-full-${STAMP}.tar.gz"
        echo "Creating full Debian container snapshot: $OUT"
        proot-distro backup --output "$OUT" debian
        echo "SUCCESS: Full OS backup saved ($(du -h "$OUT" | awk '{print $1}'))"
        ;;
    3)
        mapfile -t FILES < <(ls -1t "$BKP_DIR"/home-*.tar.gz 2>/dev/null || true)
        if [ ${#FILES[@]} -eq 0 ]; then
            echo "No home backups found in $BKP_DIR."
            exit 1
        fi
        echo "Available user backups:"
        for i in "${!FILES[@]}"; do echo "  $((i+1))) ${FILES[$i]} ($(du -h "${FILES[$i]}" | awk '{print $1}'))"; done
        read -r -p "Select backup number [1]: " num
        num=${num:-1}
        SEL="${FILES[$((num-1))]}"
        [ -f "$SEL" ] || { echo "Invalid selection."; exit 1; }
        proot-distro login --user "$TARGET_USER" --shared-tmp debian -- /usr/local/bin/restore-home "$SEL"
        ;;
    4)
        mapfile -t FILES < <(ls -1t "$BKP_DIR"/debian-full-*.tar.gz /sdcard/Download/debian-backup.tar.gz 2>/dev/null || true)
        if [ ${#FILES[@]} -eq 0 ]; then
            echo "No full OS snapshots found in $BKP_DIR."
            exit 1
        fi
        echo "Available full OS snapshots:"
        for i in "${!FILES[@]}"; do echo "  $((i+1))) ${FILES[$i]} ($(du -h "${FILES[$i]}" | awk '{print $1}'))"; done
        read -r -p "Select snapshot number [1]: " num
        num=${num:-1}
        SEL="${FILES[$((num-1))]}"
        [ -f "$SEL" ] || { echo "Invalid selection."; exit 1; }
        read -r -p "WARNING: This replaces your Debian container with '$SEL'. Continue? (y/N): " yn
        if [[ "$yn" =~ ^[Yy]$ ]]; then
            proot-distro restore "$SEL"
            echo "SUCCESS: Full Debian container restored!"
        else
            echo "Restore cancelled."
        fi
        ;;
    5)
        ls -lh "$BKP_DIR" 2>/dev/null || echo "No backups yet."
        ;;
    0)
        exit 0
        ;;
    *)
        echo "Invalid option."
        exit 1
        ;;
esac
EOF
sed -i "s|NEW_USER_PLACEHOLDER|$NEW_USER|g" "$HOME/backup-manager"
chmod +x "$HOME/backup-manager"

# Replace or append our managed Termux aliases block idempotently
touch "$TERMUX_BASHRC"
sed -i '/# --- Debian & Audio Aliases (BEGIN) ---/,/# --- Debian & Audio Aliases (END) ---/d' "$TERMUX_BASHRC"
cat << EOF >> "$TERMUX_BASHRC"

# --- Debian & Audio Aliases (BEGIN) ---
unset PROOT_NO_SECCOMP
alias debian='proot-distro login --user $NEW_USER --shared-tmp debian'
alias debian-root='proot-distro login --shared-tmp debian'
alias start-audio='pulseaudio --kill 2>/dev/null || true; pulseaudio --start --load="module-aaudio-sink" --load="module-native-protocol-tcp auth-ip-acl=127.0.0.1 auth-anonymous=1" --exit-idle-time=-1 2>/dev/null || pulseaudio --start --load="module-sles-sink" --load="module-native-protocol-tcp auth-ip-acl=127.0.0.1 auth-anonymous=1" --exit-idle-time=-1'
alias backup-manager='~/backup-manager'
alias backup-debian='proot-distro backup --output /sdcard/Download/debian-backup.tar.gz debian'
alias restore-debian='if [ -f /sdcard/Download/debian-backup.tar.gz ]; then proot-distro restore /sdcard/Download/debian-backup.tar.gz; else echo "Error: /sdcard/Download/debian-backup.tar.gz not found! Aborting safely."; fi'
EOF

if $WANT_VNC; then
    run_as_user "mkdir -p ~/.vnc"
    cat << EOF | run_as_user "cat > ~/.vnc/xstartup"
#!/bin/bash
unset SESSION_MANAGER
unset DBUS_SESSION_BUS_ADDRESS
export PULSE_SERVER=127.0.0.1
exec dbus-launch --exit-with-session $START_CMD
EOF
    run_as_user "chmod +x ~/.vnc/xstartup"

    VNC_SCRIPT_PATH="/home/$NEW_USER/start_vnc.sh"
    cat << 'EOF' | run_as_user "cat > $VNC_SCRIPT_PATH"
#!/bin/bash
vncserver -kill :1 >/dev/null 2>&1 || true
rm -rf /tmp/.X1-lock /tmp/.X11-unix/X1
vncserver :1 -geometry 1920x1080 -depth 24
EOF
    run_as_user "chmod +x $VNC_SCRIPT_PATH"

    run_as_user "grep -q \"alias startvnc=\" \"$USER_BASHRC\" 2>/dev/null || printf \"alias startvnc='~/start_vnc.sh'\nalias stopvnc='vncserver -kill :1'\n\" >> \"$USER_BASHRC\""
fi

if $WANT_X11; then
    cat << 'EOF' > "$HOME/os-power"
#!/bin/bash
HW_MODE="HW_CHOICE_PLACEHOLDER"
DE_MODE="DE_CHOICE_PLACEHOLDER"
TOUCH_MODE="TOUCH_CHOICE_PLACEHOLDER"
TARGET_USER="NEW_USER_PLACEHOLDER"
START_CMD="START_CMD_PLACEHOLDER"

if [ -n "$1" ]; then
    pmode="$1"
else
    echo -e "\n\033[1;33m>>> Select Power & GPU Profile\033[0m"
    if [ "$HW_MODE" = "1" ]; then
        echo "1) Power Saver  (Software Rendering, Low CPU & Battery)"
        echo "2) Balanced     (Native Adreno GPU: Freedreno/Turnip KGSL, Tear-Free)"
        echo "3) Performance  (Max Adreno GPU + Present-Wait Off + Box64 Dynarec)"
        echo "4) VirGL Mode   (Compatibility Fallback via virgl_test_server_android)"
        DEFAULT_PMODE=2
    elif [ "$HW_MODE" = "2" ]; then
        echo "1) Power Saver  (Software Rendering, Low CPU & Battery)"
        echo "2) Balanced     (VirGL Hardware GPU Acceleration)"
        echo "3) Performance  (VirGL GPU + Box64 Dynarec Max)"
        DEFAULT_PMODE=2
    else
        echo "1) Power Saver  (Software Rendering, Low CPU & Battery)"
        echo "2) Balanced     (Software Rendering)"
        DEFAULT_PMODE=1
    fi
    read -r -p "Choose [$DEFAULT_PMODE]: " pmode
    pmode=${pmode:-$DEFAULT_PMODE}
fi

export DISPLAY=:0
export PULSE_SERVER=127.0.0.1
unset PROOT_NO_SECCOMP

# Clean up any lingering server processes cleanly (uses pkill from procps)
pkill -9 -f "com.termux.x11" 2>/dev/null || true
pkill -9 -f "termux-x11" 2>/dev/null || true
pkill -9 -f "virgl_test_server" 2>/dev/null || true
sleep 1

# Auto-start PulseAudio TCP bridge (AAudio for Android 14+, fallback to OpenSL ES)
if ! pgrep -x pulseaudio >/dev/null 2>&1; then
    pulseaudio --start --load="module-aaudio-sink" --load="module-native-protocol-tcp auth-ip-acl=127.0.0.1 auth-anonymous=1" --exit-idle-time=-1 2>/dev/null \
        || pulseaudio --start --load="module-sles-sink" --load="module-native-protocol-tcp auth-ip-acl=127.0.0.1 auth-anonymous=1" --exit-idle-time=-1 2>/dev/null || true
fi

# Start Termux-X11 display server and bring Termux-X11 app to foreground if installed
termux-x11 :0 -ac &
sleep 2
am start --user 0 -n com.termux.x11/com.termux.x11.MainActivity >/dev/null 2>&1 || true

DEB_GPU=""
DISABLE_COMP=0

if [ "$pmode" = "1" ] || [ "$HW_MODE" = "3" ]; then
    echo "Starting in Power Saver (Software) Mode..."
    DEB_GPU="export GALLIUM_DRIVER=llvmpipe; export MESA_LOADER_DRIVER_OVERRIDE=llvmpipe;"
    DISABLE_COMP=1
elif [ "$HW_MODE" = "1" ] && [ "$pmode" = "2" ]; then
    if [ -r /dev/kgsl-3d0 ]; then
        echo "Starting in Balanced Native Adreno GPU Mode (Freedreno + Turnip KGSL)..."
        DEB_GPU="export MESA_LOADER_DRIVER_OVERRIDE=kgsl; export vblank_mode=3; export MESA_VK_WSI_PRESENT_MODE=mailbox; export LIBGL_ALWAYS_SOFTWARE=0;"
    else
        echo "/dev/kgsl-3d0 not accessible; falling back to VirGL..."
        virgl_test_server_android &
        sleep 1
        DEB_GPU="export GALLIUM_DRIVER=virpipe; export MESA_GL_VERSION_OVERRIDE=4.0; export MESA_GLES_VERSION_OVERRIDE=3.2; export LIBGL_ALWAYS_SOFTWARE=0;"
    fi
    DISABLE_COMP=0
elif [ "$HW_MODE" = "1" ] && [ "$pmode" = "3" ]; then
    if [ -r /dev/kgsl-3d0 ]; then
        echo "Starting in Performance Native Adreno GPU Mode (Max Perf + Box64 Dynarec)..."
        DEB_GPU="export MESA_LOADER_DRIVER_OVERRIDE=kgsl; export MESA_DRI3_DISABLE_PRESENT_WAIT_FENCE=1; export TU_DEBUG=noconform; export LIBGL_ALWAYS_SOFTWARE=0; export BOX64_DYNAREC_BIGBLOCK=1; export BOX64_DYNAREC_STRONGMEM=1;"
    else
        echo "/dev/kgsl-3d0 not accessible; falling back to VirGL Performance..."
        virgl_test_server_android &
        sleep 1
        DEB_GPU="export GALLIUM_DRIVER=virpipe; export MESA_GL_VERSION_OVERRIDE=4.0; export MESA_GLES_VERSION_OVERRIDE=3.2; export LIBGL_ALWAYS_SOFTWARE=0; export BOX64_DYNAREC_BIGBLOCK=1; export BOX64_DYNAREC_STRONGMEM=1;"
    fi
    DISABLE_COMP=0
elif [ "$pmode" = "4" ] || { [ "$HW_MODE" = "2" ] && [ "$pmode" = "2" ]; }; then
    echo "Starting in VirGL Hardware-Accelerated Mode..."
    virgl_test_server_android &
    sleep 1
    DEB_GPU="export GALLIUM_DRIVER=virpipe; export MESA_GL_VERSION_OVERRIDE=4.0; export MESA_GLES_VERSION_OVERRIDE=3.2; export LIBGL_ALWAYS_SOFTWARE=0;"
    DISABLE_COMP=0
elif [ "$HW_MODE" = "2" ] && [ "$pmode" = "3" ]; then
    echo "Starting in VirGL Performance Mode..."
    virgl_test_server_android &
    sleep 1
    DEB_GPU="export GALLIUM_DRIVER=virpipe; export MESA_GL_VERSION_OVERRIDE=4.0; export MESA_GLES_VERSION_OVERRIDE=3.2; export LIBGL_ALWAYS_SOFTWARE=0; export BOX64_DYNAREC_BIGBLOCK=1; export BOX64_DYNAREC_STRONGMEM=1;"
    DISABLE_COMP=0
else
    echo "Starting in Balanced Mode..."
    DEB_GPU="export GALLIUM_DRIVER=llvmpipe; export MESA_LOADER_DRIVER_OVERRIDE=llvmpipe;"
    DISABLE_COMP=1
fi

TOUCH_ENV=""
if [ "$TOUCH_MODE" = "1" ] && [ "$DE_MODE" != "1" ]; then
    TOUCH_ENV="export QT_SCALE_FACTOR=1.5; export GDK_SCALE=1.5;"
fi

COMP_BOOL="true"
if [ "$DISABLE_COMP" = "1" ]; then
    COMP_BOOL="false"
fi

# Bind /sdcard explicitly on legacy proot-distro v4 (auto-bound in proot-distro 5+)
SDCARD_BIND=""
if [ ! -d "$PREFIX/var/lib/proot-distro/containers/debian" ] && [ -d /sdcard ] && [ -r /sdcard ]; then
    SDCARD_BIND="--bind /sdcard:/sdcard"
fi

# Launch Debian desktop session
proot-distro login --user "$TARGET_USER" --shared-tmp $SDCARD_BIND debian -- /bin/bash -c "
    export DISPLAY=:0
    export PULSE_SERVER=127.0.0.1
    $DEB_GPU
    $TOUCH_ENV
    if [ '$DE_MODE' = '1' ]; then
        exec dbus-run-session -- bash -c '(sleep 3 && xfconf-query -c xfwm4 -p /general/vblank_mode -s "off" --create -t string 2>/dev/null; xfconf-query -c xfwm4 -p /general/use_compositing -s false --create -t bool 2>/dev/null || true) & exec $START_CMD'
    else
        exec dbus-run-session -- $START_CMD
    fi
"
EOF
    sed -i "s|HW_CHOICE_PLACEHOLDER|$HW_CHOICE|g" "$HOME/os-power"
    sed -i "s|DE_CHOICE_PLACEHOLDER|$DE_CHOICE|g" "$HOME/os-power"
    sed -i "s|TOUCH_CHOICE_PLACEHOLDER|$TOUCH_CHOICE|g" "$HOME/os-power"
    sed -i "s|NEW_USER_PLACEHOLDER|$NEW_USER|g" "$HOME/os-power"
    sed -i "s|START_CMD_PLACEHOLDER|$START_CMD|g" "$HOME/os-power"
    chmod +x "$HOME/os-power"
    echo "alias start-x11='~/os-power'" >> "$TERMUX_BASHRC"

    # 1-Tap Android Home Screen Shortcuts (for Termux:Widget app)
    mkdir -p "$HOME/.shortcuts"
    cat << 'EOF' > "$HOME/.shortcuts/Launch_Debian_GPU"
#!/bin/bash
exec "$HOME/os-power" 2
EOF
    cat << 'EOF' > "$HOME/.shortcuts/Stop_Debian_X11"
#!/bin/bash
pkill -9 -f "com.termux.x11" 2>/dev/null || true
pkill -9 -f "termux-x11" 2>/dev/null || true
pkill -9 -f "virgl_test_server" 2>/dev/null || true
echo "Debian X11 session stopped."
EOF
    cat << 'EOF' > "$HOME/.shortcuts/Backup_Debian"
#!/bin/bash
exec "$HOME/backup-manager"
EOF
    chmod +x "$HOME/.shortcuts/Launch_Debian_GPU" "$HOME/.shortcuts/Stop_Debian_X11" "$HOME/.shortcuts/Backup_Debian"
fi

echo "# --- Debian & Audio Aliases (END) ---" >> "$TERMUX_BASHRC"

# --- [8] Final Output ---
echo ""
echo -e "${C_GREEN}=================================================${C_RESET}"
echo -e "${C_GREEN}          SETUP COMPLETE! (V13.1)                ${C_RESET}"
echo -e "${C_GREEN}=================================================${C_RESET}"
echo -e "${C_YELLOW}IMPORTANT: Restart Termux or run 'source ~/.bashrc' for aliases to load!${C_RESET}"
echo ""
echo -e "1. Run '${C_CYAN}start-audio${C_RESET}' in Termux first if you want sound."
if $WANT_X11; then
    echo -e "2. Open the Termux-X11 app, then run '${C_CYAN}start-x11${C_RESET}' in Termux to pick your GPU/Power profile."
    echo -e "3. Inside Debian, run '${C_CYAN}gpu-test${C_RESET}' to verify Hardware GPU acceleration!"
fi
if $WANT_VNC; then
    echo -e "   (VNC: run '${C_CYAN}debian${C_RESET}' then '${C_CYAN}startvnc${C_RESET}'.)"
fi
echo ""
echo -e "${C_CYAN}--- Masterclass Pro Tips ---${C_RESET}"
if [ "$HW_CHOICE" == "1" ]; then
    echo -e "- Adreno GPU: Run '${C_YELLOW}update-gpu-drivers${C_RESET}' inside Debian anytime to update Freedreno/Turnip."
    echo -e "- Need Zink for a specific OpenGL app? Run '${C_YELLOW}gpu-zink <app>${C_RESET}' inside Debian."
fi
if [[ "$IDE_CHOICES" =~ "1" ]]; then
    echo -e "- Antigravity 2.0: Run '${C_YELLOW}update-antigravity${C_RESET}' to auto-update or '${C_YELLOW}sync-antigravity${C_RESET}' to import PC chats."
fi
if [ "$GAMING_CHOICE" == "1" ]; then
    echo -e "- Windows Apps: Double-click any .exe file or use 'Run Windows App' on your Desktop."
    echo -e "- DirectX 9-12: Run '${C_YELLOW}install-windows-graphics${C_RESET}' inside Debian to install DXVK/VKD3D."
fi
echo -e "- Open 'Software Center' on your Desktop to install apps with one click."
echo ""
echo -e "${C_GREEN}=================================================${C_RESET}"
echo -e "${C_CYAN}             github.com/Erfan2255               ${C_RESET}"
echo -e "${C_GREEN}=================================================${C_RESET}"
