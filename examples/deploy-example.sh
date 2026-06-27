#!/bin/bash
# ==============================================================================
# Toolbelt Example: Sourced Script usage
# Purpose: Illustrates how to load specific modules inside automated scripts.
# ==============================================================================

set -e

# Find the repository path relative to this script
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TOOLBELT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

# 1. Source core logging helpers and AWS connection modules directly
# shellcheck disable=SC1090
source "$TOOLBELT_DIR/modules/core.sh"
# shellcheck disable=SC1090
source "$TOOLBELT_DIR/modules/aws.sh"

tb_info "Running deploy-example.sh pipeline..."

# 2. Configure connection defaults inline or read active target
ec2-set-target "100.26.143.155" "~/.ssh/temirkhankey.pem" "ubuntu"

# 3. Use utility scp to transfer a deployment payload
tb_info "Uploading system configs to target host..."
# ec2-scp-to "./local-payload.tar.gz" "/app/warehouse/"

# 4. SSH execute some commands on remote
tb_info "Executing remote startup process..."
# ec2-ssh "uptime && uname -a"

tb_success "Deployment pipeline complete!"
