#!/bin/bash
# ==============================================================================
# Toolbelt PostgreSQL Module
# Purpose: Database connections, backups, schema reviews, and queries.
# ==============================================================================

# Prevent double sourcing
if [ -n "$_TOOLBELT_POSTGRES_LOADED" ]; then
    return 0
fi
export _TOOLBELT_POSTGRES_LOADED=1

# Pre-load defaults (aligned to standard ports and user variables)
export PGHOST="${PGHOST:-localhost}"
export PGPORT="${PGPORT:-5432}"
export PGUSER="${PGUSER:-postgres}"
export PGDATABASE="${PGDATABASE:-postgres}"

# Helper to verify psql binary is available
_tb_pg_check() {
    if ! tb_has psql; then
        tb_err "PostgreSQL client binary 'psql' is not installed or not in PATH."
        return 1
    fi
    return 0
}

# ------------------------------------------------------------------------------
# Functions
# ------------------------------------------------------------------------------

# pg-set-target: View or edit active connection parameters
# Usage: pg-set-target [host] [port] [user] [database]
pg-set-target() {
    if [ -z "$1" ]; then
        echo -e "${TB_COLOR_BOLD}Active PostgreSQL Database Target:${TB_COLOR_RESET}"
        echo -e "  Host:     ${TB_COLOR_YELLOW}$PGHOST${TB_COLOR_RESET}"
        echo -e "  Port:     ${TB_COLOR_YELLOW}$PGPORT${TB_COLOR_RESET}"
        echo -e "  User:     ${TB_COLOR_YELLOW}$PGUSER${TB_COLOR_RESET}"
        echo -e "  Database: ${TB_COLOR_YELLOW}$PGDATABASE${TB_COLOR_RESET}"
        return 0
    fi
    export PGHOST="$1"
    export PGPORT="${2:-$PGPORT}"
    export PGUSER="${3:-$PGUSER}"
    export PGDATABASE="${4:-$PGDATABASE}"
    tb_success "Database target settings updated."
}

# pg-connect: Fast interactive PostgreSQL console session
# Usage: pg-connect
pg-connect() {
    _tb_pg_check || return 1
    tb_info "Connecting to database '$PGDATABASE' on $PGHOST:$PGPORT as user '$PGUSER'..."
    psql
}

# pg-query: Direct SQL query executor returning output neatly
# Usage: pg-query "<sql-statement>"
# Example: pg-query "SELECT * FROM users LIMIT 5;"
pg-query() {
    if [ -z "$1" ]; then
        tb_err "Usage: pg-query \"<sql-statement>\""
        return 1
    fi
    _tb_pg_check || return 1
    tb_info "Executing query against '$PGDATABASE'..."
    psql -c "$1"
}

# pg-tables: List all user tables in the database schema
# Usage: pg-tables [schema-name]
# Example: pg-tables public
pg-tables() {
    _tb_pg_check || return 1
    local schema="${1:-public}"
    tb_info "Listing tables in schema '$schema'..."
    psql -c "\dt ${schema}.*"
}

# pg-dump: Dump database schema and data to a file safely
# Usage: pg-dump <output-file-name>
# Example: pg-dump production_backup.sql
pg-dump-db() {
    if [ -z "$1" ]; then
        tb_err "Usage: pg-dump-db <output-file-path>"
        return 1
    fi
    if ! tb_has pg_dump; then
        tb_err "'pg_dump' utility is not installed on this machine."
        return 1
    fi
    tb_info "Backing up database '$PGDATABASE' to file '$1'..."
    pg_dump -F c -b -v -f "$1"
    tb_success "Database dump complete: $1"
}

# pg-restore: Restore a database from a pg_dump custom format file
# Usage: pg-restore <backup-file-path>
# Example: pg-restore production_backup.sql
pg-restore-db() {
    if [ -z "$1" ] || [ ! -f "$1" ]; then
        tb_err "Usage: pg-restore-db <valid-backup-file-path>"
        return 1
    fi
    if ! tb_has pg_restore; then
        tb_err "'pg_restore' utility is not installed."
        return 1
    fi

    tb_warn "This will restore database schema/data from '$1' into active database '$PGDATABASE'."
    if tb_confirm "Are you sure you want to write to '$PGDATABASE'?" "N"; then
        tb_info "Restoring backup..."
        pg_restore -v -d "$PGDATABASE" "$1"
        tb_success "Restore complete!"
    else
        tb_info "Restore canceled."
    fi
}
