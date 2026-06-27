#!/bin/bash
# ==============================================================================
# Toolbelt Bootstrap Loader
# Usage: source bootstrap.sh
# ==============================================================================

# Ensure the script is sourced, not executed directly
if [ -n "$BASH_SOURCE" ]; then
    if [ "${BASH_SOURCE[0]}" = "${0}" ]; then
        echo "Error: This script must be sourced to modify your current shell environment."
        echo "Usage: source bootstrap.sh"
        exit 1
    fi
else
    # Fallback for shells that don't support BASH_SOURCE (like plain sh or zsh in some modes)
    # We check if $0 looks like the script name
    case "$0" in
        *bootstrap.sh)
            echo "Error: This script must be sourced to modify your current shell environment."
            echo "Usage: . ./bootstrap.sh   OR   source bootstrap.sh"
            exit 1
            ;;
    esac
fi

# Detect current directory of the toolbelt repository
if [ -n "$BASH_SOURCE" ]; then
    TOOLBELT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
elif [ -n "$ZSH_VERSION" ]; then
    TOOLBELT_DIR="$(cd "$(dirname "${(%):-%x}")" && pwd)"
else
    TOOLBELT_DIR="$(pwd)"
fi

export TOOLBELT_DIR

# 1. Source Core utility module first for colors and logging helpers
if [ -f "$TOOLBELT_DIR/modules/core.sh" ]; then
    # shellcheck disable=SC1091
    source "$TOOLBELT_DIR/modules/core.sh"
else
    echo "[err] Core module not found at $TOOLBELT_DIR/modules/core.sh"
    return 1
fi

tb_info "Initializing Toolbelt environment from ${TOOLBELT_DIR}..."

# 2. Source all other modules in alphabetical order
loaded_modules=()
failed_modules=()

for module in "$TOOLBELT_DIR"/modules/*.sh; do
    # Skip core.sh since we loaded it already
    case "$(basename "$module")" in
        core.sh) continue ;;
    esac

    if [ -f "$module" ]; then
        # shellcheck disable=SC1090
        if source "$module"; then
            loaded_modules+=("$(basename "$module" .sh)")
        else
            failed_modules+=("$(basename "$module" .sh)")
        fi
    fi
done

# 3. Print loaded summary
if [ ${#loaded_modules[@]} -gt 0 ]; then
    tb_success "Successfully loaded modules: ${loaded_modules[*]}"
fi

if [ ${#failed_modules[@]} -gt 0 ]; then
    tb_err "Failed to load modules: ${failed_modules[*]}"
fi

# 4. Perform dependency checking summary
tb_info "Checking optional toolbelt dependencies..."
missing_deps=()
for dep in git docker tmux btop htop ripgrep fd bat jq yq fzf zoxide eza ncdu tree curl wget; do
    if ! tb_has "$dep"; then
        missing_deps+=("$dep")
    fi
done

if [ ${#missing_deps[@]} -gt 0 ]; then
    tb_warn "Some tools are missing: ${missing_deps[*]}. Run './install.sh' to install them."
else
    tb_success "All dependencies satisfied!"
fi

# Add toolbelt path to helper variables for easier access
export TOOLBELT_CONFIG_DIR="$TOOLBELT_DIR/config"
export TOOLBELT_DOCS_DIR="$TOOLBELT_DIR/docs"

tb_success "Toolbelt is ready. Type 'tb-help' to see available custom helpers."

# General help function for discoverability
tb-help() {
    echo -e "${TB_COLOR_BOLD}Toolbelt Command Directory:${TB_COLOR_RESET}"
    echo -e "--------------------------------------------------------"
    if tb_has dps; then
        echo -e "  ${TB_COLOR_GREEN}Docker Module:${TB_COLOR_RESET}"
        echo -e "    dps       - Beautiful, compact container list"
        echo -e "    dlogs     - Search logs inside containers"
        echo -e "    dfollow   - Tail logs in real-time"
        echo -e "    dex       - Execute interactive shell in container"
        echo -e "    dstats    - Format docker resource stats"
        echo -e "    dinspect  - Colorized inspect properties"
        echo -e "    dclean    - Remove exited and cleanup dangling resources"
        echo -e "    dprune    - Delete all unused docker files/volumes/images"
        echo -e "    dimg/dvol - List images and volumes neatly"
    fi
    if tb_has gs; then
        echo -e "  ${TB_COLOR_GREEN}Git Module:${TB_COLOR_RESET}"
        echo -e "    gs        - Git short status"
        echo -e "    gl        - Beautiful graph commit logs"
        echo -e "    gb        - Git branches list"
        echo -e "    gco       - Git checkout wrapper"
        echo -e "    gc        - Safe Git commit"
        echo -e "    gp        - Safe Git push"
    fi
    echo -e "  ${TB_COLOR_GREEN}Linux Module:${TB_COLOR_RESET}"
    echo -e "    pfind     - Quick process finder by name"
    echo -e "    syslogs   - Short-hand system log tailing"
    echo -e "    ports     - List open networking ports"
    echo -e "  ${TB_COLOR_GREEN}AWS Module:${TB_COLOR_RESET}"
    echo -e "    ec2-ssh   - Safe EC2 SSH wrapper"
    echo -e "  ${TB_COLOR_GREEN}Postgres Module:${TB_COLOR_RESET}"
    echo -e "    pg-tables - List database tables easily"
    echo -e "--------------------------------------------------------"
    echo -e "View Markdown guides inside ${TB_COLOR_YELLOW}${TOOLBELT_DOCS_DIR}/${NC}"
}
