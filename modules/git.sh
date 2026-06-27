#!/bin/bash
# ==============================================================================
# Toolbelt Git Module
# Purpose: Safe Git commands, log visualizations, and interactive checkout.
# ==============================================================================

# Prevent double sourcing
if [ -n "$_TOOLBELT_GIT_LOADED" ]; then
    return 0
fi
export _TOOLBELT_GIT_LOADED=1

# Helper to verify inside git repository
_tb_git_check() {
    if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
        tb_err "Not a Git repository (or any of the parent directories)."
        return 1
    fi
    return 0
}

# ------------------------------------------------------------------------------
# Functions
# ------------------------------------------------------------------------------

# gco: Git checkout with interactive fzf support
# Usage: gco [branch-name]
# Example: gco (displays list of branches to select)
gco() {
    _tb_git_check || return 1
    if [ -z "$1" ] && tb_has fzf; then
        local branch
        # Get local and remote branches (remove remotes/origin/ prefix cleanly)
        branch=$(git branch -a --color=always | grep -v 'HEAD ->' | fzf --ansi --height=40% --border | tr -d '[:space:]*')
        if [ -n "$branch" ]; then
            # If it's a remote branch, strip origin/ and track it
            if [[ "$branch" == "remotes/origin/"* ]]; then
                local local_branch="${branch#remotes/origin/}"
                git checkout -t "origin/$local_branch"
            else
                git checkout "$branch"
            fi
        fi
    else
        git checkout "$@"
    fi
}

# gc: Git commit with prompt fallback
# Usage: gc [commit message]
# Example: gc "Fix null pointer exception"
gc() {
    _tb_git_check || return 1
    if [ -z "$1" ]; then
        printf "Enter commit message: "
        read -r msg
        if [ -z "$msg" ]; then
            tb_err "Commit message cannot be empty."
            return 1
        fi
        git commit -m "$msg"
    else
        git commit -m "$*"
    fi
}

# gp: Git push with protection check on default branches
# Usage: gp [remote-and-branch-options]
# Example: gp origin feature-1
gp() {
    _tb_git_check || return 1
    local branch
    branch=$(git rev-parse --abbrev-ref HEAD 2>/dev/null)
    
    if [ "$branch" = "master" ] || [ "$branch" = "main" ] || [ "$branch" = "production" ] || [ "$branch" = "prod" ]; then
        tb_warn "You are currently on protected branch '$branch'."
        if ! tb_confirm "Are you sure you want to push directly to '$branch'?" "N"; then
            tb_info "Push action aborted."
            return 1
        fi
    fi
    git push "$@"
}

# gl: Git log with beautiful graph layout
# Usage: gl [limit-number]
# Example: gl 10
gl() {
    _tb_git_check || return 1
    local limit="${1:-15}"
    git log -n "$limit" --graph --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset' --abbrev-commit
    echo ""
}

# ------------------------------------------------------------------------------
# Aliases
# ------------------------------------------------------------------------------
alias gs="git status -sb"
alias gb="git branch -vv"
alias lg="lazygit"
