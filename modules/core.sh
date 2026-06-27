#!/bin/bash
# ==============================================================================
# Toolbelt Core Utility Module
# Purpose: Shared utility functions, logging, and environment detection.
# ==============================================================================

# Prevent double sourcing
if [ -n "$_TOOLBELT_CORE_LOADED" ]; then
    return 0
fi
export _TOOLBELT_CORE_LOADED=1

# ANSI escape codes for colors (only if output is a terminal)
if [ -t 1 ]; then
    export TB_COLOR_RED='\033[0;31m'
    export TB_COLOR_GREEN='\033[0;32m'
    export TB_COLOR_YELLOW='\033[0;33m'
    export TB_COLOR_BLUE='\033[0;34m'
    export TB_COLOR_MAGENTA='\033[0;35m'
    export TB_COLOR_CYAN='\033[0;36m'
    export TB_COLOR_BOLD='\033[1m'
    export TB_COLOR_RESET='\033[0m'
else
    export TB_COLOR_RED=''
    export TB_COLOR_GREEN=''
    export TB_COLOR_YELLOW=''
    export TB_COLOR_BLUE=''
    export TB_COLOR_MAGENTA=''
    export TB_COLOR_CYAN=''
    export TB_COLOR_BOLD=''
    export TB_COLOR_RESET=''
fi

# Print status messages
tb_info() {
    printf "${TB_COLOR_BLUE}[info]${TB_COLOR_RESET} %s\n" "$*"
}

tb_success() {
    printf "${TB_COLOR_GREEN}[ok]  ${TB_COLOR_RESET} %s\n" "$*"
}

tb_warn() {
    printf "${TB_COLOR_YELLOW}[warn]${TB_COLOR_RESET} %s\n" "$*" >&2
}

tb_err() {
    printf "${TB_COLOR_RED}[err] ${TB_COLOR_RESET} %s\n" "$*" >&2
}

# Check if a command exists in the system PATH
tb_has() {
    command -v "$1" >/dev/null 2>&1
}

# Prompt user for yes/no confirmation (safe default)
tb_confirm() {
    local prompt="${1:-Are you sure?}"
    local default="${2:-N}"
    local response

    if [ "$default" = "Y" ]; then
        prompt="$prompt [Y/n]: "
    else
        prompt="$prompt [y/N]: "
    fi

    printf "%s" "$prompt"
    read -r response

    # Handle default values
    if [ -z "$response" ]; then
        response="$default"
    fi

    case "$response" in
        [yY]|[yY][eE][sS])
            return 0
            ;;
        *)
            return 1
            ;;
    esac
}
