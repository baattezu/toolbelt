#!/bin/bash
# ==============================================================================
# Toolbelt Docker Module
# Purpose: Functions and aliases for container, image, and resource workflows.
# ==============================================================================

# Prevent double sourcing
if [ -n "$_TOOLBELT_DOCKER_LOADED" ]; then
    return 0
fi
export _TOOLBELT_DOCKER_LOADED=1

# Helper to verify Docker daemon is running
_tb_docker_check() {
    if ! docker info >/dev/null 2>&1; then
        tb_err "Docker daemon is not running or accessible in current context."
        return 1
    fi
    return 0
}

# ------------------------------------------------------------------------------
# Functions
# ------------------------------------------------------------------------------

# dps: Beautiful, compact container list
# Usage: dps [additional-docker-ps-flags]
# Example: dps -a
dps() {
    _tb_docker_check || return 1
    docker ps --format "table {{.ID}}\t{{.Names}}\t{{.Status}}\t{{.Ports}}" "$@"
}

# dlogs: View logs with search/filtering capabilities
# Usage: dlogs <container-name-or-id> [search-query]
# Example: dlogs web-server "error"
dlogs() {
    if [ -z "$1" ]; then
        tb_err "Usage: dlogs <container-name-or-id> [search-query]"
        return 1
    fi
    _tb_docker_check || return 1
    
    if [ -n "$2" ]; then
        tb_info "Filtering logs of '$1' for query: '$2'..."
        docker logs "$1" 2>&1 | grep -i "$2"
    else
        docker logs "$1"
    fi
}

# dfollow: Tail container logs in real-time
# Usage: dfollow <container-name-or-id> [tail-count]
# Example: dfollow database 200
dfollow() {
    if [ -z "$1" ]; then
        tb_err "Usage: dfollow <container-name-or-id> [tail-count]"
        return 1
    fi
    _tb_docker_check || return 1
    local limit="${2:-100}"
    docker logs -f --tail "$limit" "$1"
}

# dex: Quick interactive shell wrapper (exec)
# Usage: dex <container-name-or-id> [shell-binary]
# Example: dex backend sh
dex() {
    if [ -z "$1" ]; then
        tb_err "Usage: dex <container-name-or-id> [shell-binary]"
        return 1
    fi
    _tb_docker_check || return 1
    
    local shell_bin="${2:-bash}"
    tb_info "Attempting to execute '$shell_bin' inside '$1'..."
    if ! docker exec -it "$1" "$shell_bin" 2>/dev/null; then
        tb_warn "Failed to execute '$shell_bin'. Falling back to 'sh'..."
        docker exec -it "$1" sh
    fi
}

# dstats: Resource consumption stats formatted clearly
# Usage: dstats
dstats() {
    _tb_docker_check || return 1
    docker stats --format "table {{.Name}}\t{{.CPUPerc}}\t{{.MemUsage}}\t{{.MemPerc}}\t{{.NetIO}}\t{{.BlockIO}}"
}

# dinspect: Colorized inspect properties
# Usage: dinspect <container-name-or-id>
# Example: dinspect redis
dinspect() {
    if [ -z "$1" ]; then
        tb_err "Usage: dinspect <container-name-or-id>"
        return 1
    fi
    _tb_docker_check || return 1
    
    if tb_has jq; then
        docker inspect "$1" | jq '.'
    else
        docker inspect "$1"
    fi
}

# dclean: Remove exited containers, dangling volumes, and unused networks
# Usage: dclean
dclean() {
    _tb_docker_check || return 1
    
    tb_warn "This will remove all stopped containers, dangling volumes, and unused networks."
    if tb_confirm "Proceed with cleanup?" "N"; then
        tb_info "Removing stopped containers..."
        docker container prune -f
        tb_info "Removing dangling volumes..."
        docker volume prune -f
        tb_info "Removing dangling networks..."
        docker network prune -f
        tb_success "Cleanup complete!"
    else
        tb_info "Cleanup canceled."
    fi
}

# dprune: Complete system prune
# Usage: dprune
dprune() {
    _tb_docker_check || return 1
    
    tb_warn "This will perform a complete system prune (images, containers, networks, and optionally volumes)."
    if tb_confirm "Are you absolutely sure you want to prune everything?" "N"; then
        if tb_confirm "Include volumes in the prune?" "N"; then
            docker system prune -a --volumes -f
        else
            docker system prune -a -f
        fi
        tb_success "System prune completed!"
    else
        tb_info "Prune canceled."
    fi
}

# dimg: Show Docker images, sizes, and IDs neatly
# Usage: dimg
dimg() {
    _tb_docker_check || return 1
    docker images --format "table {{.Repository}}\t{{.Tag}}\t{{.ID}}\t{{.Size}}"
}

# dvol: List Docker volumes
# Usage: dvol
dvol() {
    _tb_docker_check || return 1
    docker volume ls
}

# ------------------------------------------------------------------------------
# Aliases
# ------------------------------------------------------------------------------
alias dco="docker compose"
alias dld="lazydocker"
