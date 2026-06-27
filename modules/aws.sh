#!/bin/bash
# ==============================================================================
# Toolbelt AWS EC2 Module
# Purpose: Connection profiles, safe SSH sessions, and file transfers (SCP).
# ==============================================================================

# Prevent double sourcing
if [ -n "$_TOOLBELT_AWS_LOADED" ]; then
    return 0
fi
export _TOOLBELT_AWS_LOADED=1

# Configure connection profile defaults (pre-loaded from workspace context if available)
export EC2_DEFAULT_IP="${SERVER_IP:-100.26.143.155}"
export EC2_DEFAULT_KEY="${SSH_KEY:-~/.ssh/temirkhankey.pem}"
export EC2_DEFAULT_USER="ubuntu"

# ------------------------------------------------------------------------------
# Functions
# ------------------------------------------------------------------------------

# ec2-set-target: View or configure active target session profile
# Usage: ec2-set-target [ip] [key-path] [ssh-user]
ec2-set-target() {
    if [ -z "$1" ]; then
        echo -e "${TB_COLOR_BOLD}Active EC2 Connection Profile:${TB_COLOR_RESET}"
        echo -e "  IP:   ${TB_COLOR_YELLOW}$EC2_DEFAULT_IP${TB_COLOR_RESET}"
        echo -e "  Key:  ${TB_COLOR_YELLOW}$EC2_DEFAULT_KEY${TB_COLOR_RESET}"
        echo -e "  User: ${TB_COLOR_YELLOW}$EC2_DEFAULT_USER${TB_COLOR_RESET}"
        return 0
    fi
    export EC2_DEFAULT_IP="$1"
    export EC2_DEFAULT_KEY="${2:-$EC2_DEFAULT_KEY}"
    export EC2_DEFAULT_USER="${3:-ubuntu}"
    tb_success "EC2 default connection profile updated."
}

# ec2-ssh: Fast, secure SSH connection using active profile or custom parameters
# Usage: ec2-ssh [ip] [key-path] [user]
# Example: ec2-ssh (connects to default profile instance)
ec2-ssh() {
    local ip="${1:-$EC2_DEFAULT_IP}"
    local key="${2:-$EC2_DEFAULT_KEY}"
    local user="${3:-$EC2_DEFAULT_USER}"

    # Resolve home directory tilde if exists
    key="${key/#\~/$HOME}"

    if [ -z "$ip" ]; then
        tb_err "EC2 Target IP is not set. Run 'ec2-set-target <ip>' first."
        return 1
    fi
    if [ -z "$key" ] || [ ! -f "$key" ]; then
        tb_err "SSH Key file not found or path is empty: '$key'"
        return 1
    fi

    tb_info "Opening secure SSH shell to $user@$ip..."
    ssh -i "$key" "$user@$ip"
}

# ec2-scp-to: Secure file transfer TO remote EC2 instance
# Usage: ec2-scp-to <local-file-path> <remote-destination-path> [ip] [key] [user]
ec2-scp-to() {
    if [ -z "$1" ] || [ -z "$2" ]; then
        tb_err "Usage: ec2-scp-to <local-file> <remote-destination-path> [ip] [key] [user]"
        return 1
    fi
    local local_file="$1"
    local remote_dest="$2"
    local ip="${3:-$EC2_DEFAULT_IP}"
    local key="${4:-$EC2_DEFAULT_KEY}"
    local user="${5:-$EC2_DEFAULT_USER}"

    key="${key/#\~/$HOME}"

    if [ -z "$ip" ] || [ ! -f "$key" ]; then
        tb_err "EC2 Profile parameters missing or invalid."
        return 1
    fi

    tb_info "Copying $local_file -> $user@$ip:$remote_dest..."
    scp -i "$key" "$local_file" "$user@$ip:$remote_dest"
}

# ec2-scp-from: Secure file transfer FROM remote EC2 instance
# Usage: ec2-scp-from <remote-source-path> <local-destination-path> [ip] [key] [user]
ec2-scp-from() {
    if [ -z "$1" ] || [ -z "$2" ]; then
        tb_err "Usage: ec2-scp-from <remote-source-file> <local-destination-path> [ip] [key] [user]"
        return 1
    fi
    local remote_file="$1"
    local local_dest="$2"
    local ip="${3:-$EC2_DEFAULT_IP}"
    local key="${4:-$EC2_DEFAULT_KEY}"
    local user="${5:-$EC2_DEFAULT_USER}"

    key="${key/#\~/$HOME}"

    if [ -z "$ip" ] || [ ! -f "$key" ]; then
        tb_err "EC2 Profile parameters missing or invalid."
        return 1
    fi

    tb_info "Copying $user@$ip:$remote_file -> $local_dest..."
    scp -i "$key" "$user@$ip:$remote_file" "$local_dest"
}
