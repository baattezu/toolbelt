#!/bin/bash
# ==============================================================================
# Toolbelt Linux Module
# Purpose: System shortcuts, log tailing, process finding, and tool wraps.
# ==============================================================================

# Prevent double sourcing
if [ -n "$_TOOLBELT_LINUX_LOADED" ]; then
    return 0
fi
export _TOOLBELT_LINUX_LOADED=1

# ------------------------------------------------------------------------------
# Functions
# ------------------------------------------------------------------------------

# pfind: Search running processes by name
# Usage: pfind <process-name>
# Example: pfind java
pfind() {
    if [ -z "$1" ]; then
        tb_err "Usage: pfind <process-name>"
        return 1
    fi
    ps aux | grep -i "$1" | grep -v grep
}

# ports: List all open ports currently listening
# Usage: ports
ports() {
    tb_info "Checking open listening ports..."
    if tb_has lsof; then
        lsof -i -P -n | grep LISTEN
    elif tb_has ss; then
        ss -tuln
    elif tb_has netstat; then
        netstat -tuln
    else
        tb_err "None of lsof, ss, or netstat are installed on this machine."
        return 1
    fi
}

# syslogs: Read system logs using journalctl or standard syslog files
# Usage: syslogs [line-count]
# Example: syslogs 100
syslogs() {
    local limit="${1:-50}"
    if tb_has journalctl; then
        tb_info "Tailing journalctl logs (limit: $limit)..."
        journalctl -n "$limit" -f
    elif [ -f /var/log/syslog ]; then
        tb_info "Tailing /var/log/syslog..."
        tail -n "$limit" -f /var/log/syslog
    elif [ -f /var/log/messages ]; then
        tb_info "Tailing /var/log/messages..."
        tail -n "$limit" -f /var/log/messages
    else
        tb_err "Could not find journalctl or standard system log files in /var/log."
        return 1
    fi
}

# ------------------------------------------------------------------------------
# Tool Wrappers & Aliases
# ------------------------------------------------------------------------------

# Modern ls (eza) fallback
if tb_has eza; then
    alias ls="eza --color=always --group-directories-first --icons"
    alias ll="eza -la --color=always --group-directories-first --icons"
else
    if [[ "$OSTYPE" == "darwin"* ]]; then
        alias ls="ls -G"
        alias ll="ls -laG"
    else
        alias ls="ls --color=auto"
        alias ll="ls -la --color=auto"
    fi
fi

# Modern cat (bat) fallback
if tb_has bat; then
    alias cat="bat --style=plain"
    alias preview="bat"
fi

# Zoxide initialization for quick directories jumping
if tb_has zoxide; then
    eval "$(zoxide init bash)"
fi

# Search utilities defaults
if tb_has rg; then
    alias grep="rg"
fi

# Interactive process monitors fallback
alias topm="htop"
if tb_has btop; then
    alias topm="btop"
fi

# NCdu quick disk usage check
alias dspace="ncdu --color dark"
