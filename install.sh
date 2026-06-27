#!/bin/bash
# ==============================================================================
# Toolbelt Idempotent Installer
# Purpose: Detects OS, checks dependencies, and offers to install missing tools.
# ==============================================================================

set -e

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo "============================================="
echo -e "${GREEN}Toolbelt System Dependencies Installer${NC}"
echo "============================================="

# Detect OS
OS_TYPE="unknown"
if [[ "$OSTYPE" == "darwin"* ]]; then
    OS_TYPE="macos"
elif [ -f /etc/os-release ]; then
    # shellcheck disable=SC1091
    . /etc/os-release
    if [[ "$ID" == "ubuntu" ]] || [[ "$ID_LIKE" == *"ubuntu"* ]]; then
        OS_TYPE="ubuntu"
    elif [[ "$ID" == "debian" ]] || [[ "$ID_LIKE" == *"debian"* ]]; then
        OS_TYPE="debian"
    fi
fi

if [ "$OS_TYPE" = "unknown" ]; then
    echo -e "${RED}[err] Unsupported operating system: $OSTYPE. Only macOS, Ubuntu, and Debian are supported.${NC}"
    exit 1
fi

echo -e "Detected OS: ${BLUE}$OS_TYPE${NC}"

# Define dependencies and their command equivalents for verification
# Format: "binary_name:package_name_brew:package_name_apt"
DEPS=(
    "git:git:git"
    "docker:docker:docker.io"
    "docker-compose:docker-compose:docker-compose-v2"
    "lazydocker:lazydocker:lazydocker"
    "lazygit:lazygit:lazygit"
    "tmux:tmux:tmux"
    "btop:btop:btop"
    "htop:htop:htop"
    "rg:ripgrep:ripgrep"
    "fd:fd:fd-find"
    "bat:bat:bat"
    "jq:jq:jq"
    "yq:yq:yq"
    "fzf:fzf:fzf"
    "zoxide:zoxide:zoxide"
    "eza:eza:eza"
    "ncdu:ncdu:ncdu"
    "tree:tree:tree"
    "curl:curl:curl"
    "wget:wget:wget"
)

missing_packages=()
installed_packages=()

# Verify package manager exists
if [ "$OS_TYPE" = "macos" ]; then
    if ! command -v brew >/dev/null 2>&1; then
        echo -e "${RED}[err] Homebrew is required on macOS, but not found. Please install it first: https://brew.sh/${NC}"
        exit 1
    fi
else
    if ! command -v apt-get >/dev/null 2>&1; then
        echo -e "${RED}[err] apt-get package manager is missing on this Linux host.${NC}"
        exit 1
    fi
fi

# Check which packages are missing
echo "Checking existing utilities..."
for item in "${DEPS[@]}"; do
    IFS=":" read -r cmd brew_pkg apt_pkg <<< "$item"
    
    # Special checks for binaries that have different names (like fd on Debian/Ubuntu)
    check_cmd="$cmd"
    if [ "$OS_TYPE" != "macos" ] && [ "$cmd" = "fd" ]; then
        if command -v fdfind >/dev/null 2>&1; then
            check_cmd="fdfind"
        fi
    fi

    if command -v "$check_cmd" >/dev/null 2>&1; then
        installed_packages+=("$cmd")
    else
        if [ "$OS_TYPE" = "macos" ]; then
            missing_packages+=("$cmd:$brew_pkg")
        else
            missing_packages+=("$cmd:$apt_pkg")
        fi
    fi
done

echo -e "Found ${GREEN}${#installed_packages[@]}${NC} installed tools."

if [ "${#missing_packages[@]}" -eq 0 ]; then
    echo -e "${GREEN}All toolbelt dependencies are already installed!${NC}"
    exit 0
fi

echo -e "The following ${YELLOW}${#missing_packages[@]}${NC} tools are missing:"
for item in "${missing_packages[@]}"; do
    IFS=":" read -r name pkg <<< "$item"
    echo "  - $name (package: $pkg)"
done

# Confirm before installing
printf "\nDo you want to install missing packages? [y/N]: "
read -r response
if [[ "$response" =~ ^[yY]([eE][sS])?$ ]]; then
    if [ "$OS_TYPE" = "macos" ]; then
        echo "Updating Homebrew..."
        brew update
        for item in "${missing_packages[@]}"; do
            IFS=":" read -r name pkg <<< "$item"
            echo -e "${YELLOW}Installing $name via Homebrew...${NC}"
            brew install "$pkg" || echo -e "${RED}Failed to install $pkg${NC}"
        done
    else
        echo "Updating package lists (sudo apt-get update)..."
        sudo apt-get update
        for item in "${missing_packages[@]}"; do
            IFS=":" read -r name pkg <<< "$item"
            echo -e "${YELLOW}Installing $name via apt...${NC}"
            
            # Special repositories/steps for external tools on Linux if standard apt doesn't have them
            if [ "$pkg" = "lazydocker" ]; then
                echo "Installing lazydocker binary directly..."
                curl -s https://raw.githubusercontent.com/jesseduffield/lazydocker/master/scripts/install_update_linux.sh | bash
            elif [ "$pkg" = "lazygit" ]; then
                echo "Installing lazygit binary directly..."
                LAZYGIT_VERSION=$(curl -s "https://api.github.com/repos/jesseduffield/lazygit/releases/latest" | grep -Po '"tag_name": "v\K[^"]*')
                curl -sLo lazygit.tar.gz "https://github.com/jesseduffield/lazygit/releases/latest/download/lazygit_${LAZYGIT_VERSION}_Linux_x86_64.tar.gz"
                tar xf lazygit.tar.gz lazygit
                sudo install lazygit /usr/local/bin
                rm lazygit lazygit.tar.gz
            elif [ "$pkg" = "eza" ]; then
                echo "Installing eza repository source..."
                sudo mkdir -p /etc/apt/keyrings
                wget -qO- https://raw.githubusercontent.com/eza-community/eza/main/deb.asc | sudo gpg --dearmor -o /etc/apt/keyrings/gierens.gpg
                echo "deb [signed-by=/etc/apt/keyrings/gierens.gpg] http://deb.gierens.de stable main" | sudo tee /etc/apt/sources.list.d/gierens.list
                sudo apt-get update
                sudo apt-get install -y eza
            else
                sudo apt-get install -y "$pkg" || echo -e "${RED}Failed to install $pkg${NC}"
            fi
        done
    fi
    echo -e "${GREEN}Installation process completed!${NC}"
else
    echo "Installation skipped."
fi
