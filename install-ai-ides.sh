#!/bin/bash
#
# Standalone AI IDEs Installer for Linux (Debian/Ubuntu/PRoot/Raspberry Pi/x86_64)
# Installs Google Antigravity 2.0 (Auto-Latest) & Reasonix Desktop GUI
#
set -e

# --- Colors ---
C_BLUE='\033[1;34m'
C_GREEN='\033[1;32m'
C_YELLOW='\033[1;33m'
C_CYAN='\033[1;36m'
C_RED='\033[1;31m'
C_RESET='\033[0m'

echo -e "${C_CYAN}"
echo "=========================================================="
echo "      AI IDEs Installer (Antigravity 2.0 & Reasonix)      "
echo "=========================================================="
echo -e "${C_RESET}"

# Check for root/sudo
if [ "$EUID" -ne 0 ]; then
    SUDO="sudo"
else
    SUDO=""
fi

# Detect Architecture
ARCH=$(uname -m)
echo -e "Detected Architecture: ${C_YELLOW}$ARCH${C_RESET}"
if [ "$ARCH" != "aarch64" ] && [ "$ARCH" != "arm64" ] && [ "$ARCH" != "x86_64" ]; then
    echo -e "${C_RED}Error: Architecture $ARCH is not supported. Required: ARM64 or x86_64.${C_RESET}"
    exit 1
fi

# Install Dependencies
echo -e "\n${C_BLUE}>>> [1/3] Installing Dependencies...${C_RESET}"
$SUDO apt-get update
$SUDO apt-get install -y --no-install-recommends curl wget tar jq libnss3 libsecret-1-0 libx11-xcb1 libgbm1 xdg-utils zenity fonts-noto-core fonts-dejavu fontconfig || true
$SUDO apt-get install -y --no-install-recommends libasound2t64 || $SUDO apt-get install -y --no-install-recommends libasound2 || true

# --- Function: Install Google Antigravity 2.0 ---
install_antigravity() {
    echo -e "\n${C_BLUE}>>> [2/3] Installing Google Antigravity 2.0 (Auto-Latest)...${C_RESET}"
    $SUDO mkdir -p /opt/antigravity /usr/share/applications

    if [ "$ARCH" == "aarch64" ] || [ "$ARCH" == "arm64" ]; then
        TARGET_ARCH="linux-arm"
    else
        TARGET_ARCH="linux-x64"
    fi
    FALLBACK_URL="https://storage.googleapis.com/antigravity-public/antigravity-hub/2.39.0-6460267027103744/${TARGET_ARCH}/Antigravity.tar.gz"

    echo "Checking for latest release from antigravity.google/download..."
    DOWNLOAD_URL=$(curl -fsSL --max-time 15 -A "Mozilla/5.0" "https://antigravity.google/download" 2>/dev/null \
        | grep -oE "https://storage\.googleapis\.com/antigravity-public/antigravity-hub/[^\"' <>]+/${TARGET_ARCH}/Antigravity\.tar\.gz" | head -n 1 || true)

    if [ -z "$DOWNLOAD_URL" ]; then
        echo -e "${C_YELLOW}Could not auto-detect latest URL; using fallback (v2.39.0)...${C_RESET}"
        DOWNLOAD_URL="$FALLBACK_URL"
    fi

    echo "Downloading from: $DOWNLOAD_URL"
    if curl -fL --progress-bar --max-time 300 "$DOWNLOAD_URL" -o /tmp/Antigravity.tar.gz; then
        $SUDO rm -rf /opt/antigravity/*
        $SUDO tar -xzf /tmp/Antigravity.tar.gz -C /opt/antigravity --strip-components=1
        rm -f /tmp/Antigravity.tar.gz
    else
        rm -f /tmp/Antigravity.tar.gz
        echo -e "${C_YELLOW}⚠ Could not download Antigravity (check network or VPN). Run 'update-antigravity' later once connected.${C_RESET}"
    fi

    # Create wrapper binary with robust detection
    cat << 'EOF' | $SUDO tee /usr/local/bin/antigravity > /dev/null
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
    $SUDO chmod +x /usr/local/bin/antigravity

    # Detect icon
    ICON_PATH="/opt/antigravity/resources/app/resources/linux/code.png"
    if [ ! -f "$ICON_PATH" ]; then
        FOUND_ICON=$(find /opt/antigravity -maxdepth 5 -type f \( -name "antigravity.png" -o -name "code.png" -o -name "icon.ico" -o -name "*.png" \) | head -n 1 || true)
        if [ -n "$FOUND_ICON" ]; then
            ICON_PATH="$FOUND_ICON"
        else
            ICON_PATH="utilities-terminal"
        fi
    fi

    # Create Desktop Launcher
    cat << EOF | $SUDO tee /usr/share/applications/antigravity.desktop > /dev/null
[Desktop Entry]
Version=1.0
Type=Application
Name=Google Antigravity 2.0
Comment=AI-Powered Agentic IDE
Exec=/usr/local/bin/antigravity %F
Icon=$ICON_PATH
Terminal=false
Categories=Development;IDE;
StartupNotify=true
EOF
    $SUDO chmod +x /usr/share/applications/antigravity.desktop

    # Copy to user Desktop if exists
    if [ -d "$HOME/Desktop" ]; then
        cp /usr/share/applications/antigravity.desktop "$HOME/Desktop/Antigravity_2.0.desktop" 2>/dev/null || true
        chmod +x "$HOME/Desktop/Antigravity_2.0.desktop" 2>/dev/null || true
    fi

    # One-command updater helper
    cat << 'EOF' | $SUDO tee /usr/local/bin/update-antigravity > /dev/null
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
echo "Antigravity updated successfully to $VERSION_STR!"
EOF
    $SUDO chmod +x /usr/local/bin/update-antigravity

    echo -e "${C_GREEN}✔ Google Antigravity 2.0 installed successfully!${C_RESET}"
}

# --- Function: Install Reasonix Desktop ---
install_reasonix() {
    echo -e "\n${C_BLUE}>>> [3/3] Installing Reasonix Desktop...${C_RESET}"
    $SUDO mkdir -p /opt/reasonix /tmp/reasonix_download /usr/share/applications

    if [ "$ARCH" == "aarch64" ] || [ "$ARCH" == "arm64" ]; then
        MATCH_PATTERN="browser_download_url.*reasonix-linux-arm64\.tar\.gz"
    else
        MATCH_PATTERN="browser_download_url.*reasonix-linux-amd64\.tar\.gz"
    fi

    echo "Fetching latest Reasonix release..."
    LATEST_URL=$(curl -fsSL --max-time 15 -A "Mozilla/5.0" "https://api.github.com/repos/esengine/DeepSeek-Reasonix/releases/latest" 2>/dev/null \
        | grep -E "$MATCH_PATTERN" | head -n 1 | cut -d '"' -f 4 || true)

    REASONIX_EXEC=""
    if [ -n "$LATEST_URL" ]; then
        echo "Downloading Reasonix from: $LATEST_URL"
        curl -fL --progress-bar "$LATEST_URL" -o /tmp/reasonix_download/reasonix.tar.gz
        $SUDO rm -rf /opt/reasonix/*
        $SUDO tar -xzf /tmp/reasonix_download/reasonix.tar.gz -C /opt/reasonix
        rm -rf /tmp/reasonix_download

        REASONIX_BIN=$(find /opt/reasonix -type f -executable -name 'reasonix*' 2>/dev/null | head -n 1 || true)
        if [ -n "$REASONIX_BIN" ]; then
            cat << EOF | $SUDO tee /usr/local/bin/reasonix > /dev/null
#!/bin/bash
exec "$REASONIX_BIN" --no-sandbox "\$@"
EOF
            $SUDO chmod +x /usr/local/bin/reasonix
            REASONIX_EXEC="/usr/local/bin/reasonix"
        fi
    else
        echo -e "${C_YELLOW}⚠ Direct release archive not found via API, falling back to npm...${C_RESET}"
        rm -rf /tmp/reasonix_download
        $SUDO apt-get install -y --no-install-recommends nodejs npm || true
        $SUDO npm install -g @esengine/reasonix || $SUDO npm install -g reasonix || true
        REASONIX_EXEC=$(command -v reasonix 2>/dev/null || true)
    fi

    if [ -n "$REASONIX_EXEC" ]; then
        cat << EOF | $SUDO tee /usr/share/applications/reasonix.desktop > /dev/null
[Desktop Entry]
Version=1.0
Type=Application
Name=Reasonix Desktop
Comment=DeepSeek & AI Reasoning Canvas
Exec=$REASONIX_EXEC %F
Icon=text-editor
Terminal=false
Categories=Development;IDE;
StartupNotify=true
EOF
        $SUDO chmod +x /usr/share/applications/reasonix.desktop

        if [ -d "$HOME/Desktop" ]; then
            cp /usr/share/applications/reasonix.desktop "$HOME/Desktop/Reasonix_Desktop.desktop" 2>/dev/null || true
            chmod +x "$HOME/Desktop/Reasonix_Desktop.desktop" 2>/dev/null || true
        fi
        echo -e "${C_GREEN}✔ Reasonix Desktop installed successfully!${C_RESET}"
    else
        echo -e "${C_YELLOW}⚠ Reasonix binary could not be installed automatically. Skipping shortcut creation.${C_RESET}"
    fi
}

# Run Installation
install_antigravity
install_reasonix

echo ""
echo -e "${C_GREEN}==========================================================${C_RESET}"
echo -e "${C_GREEN}   AI Desktop GUI Setup Complete!                         ${C_RESET}"
echo -e "${C_GREEN}==========================================================${C_RESET}"
echo -e "You can launch them via:"
echo -e "  1. Terminal:  ${C_CYAN}antigravity${C_RESET}  or  ${C_CYAN}reasonix${C_RESET}"
echo -e "  2. Update:    ${C_CYAN}update-antigravity${C_RESET}"
echo -e "  3. Desktop:   Double-click the icons on your Desktop or Menu"
echo ""
