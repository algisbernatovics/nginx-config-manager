#!/bin/bash

# ANSI styling for a denser, more readable terminal UI.
RESET='\033[0m'
BOLD='\033[1m'
DIM='\033[2m'
RED='\033[38;5;203m'
GREEN='\033[38;5;76m'
YELLOW='\033[38;5;220m'
BLUE='\033[38;5;75m'
CYAN='\033[38;5;81m'
MAGENTA='\033[38;5;171m'
GRAY='\033[38;5;245m'

# Backward-compatible alias used by older code paths.
NC="$RESET"

# Constants for paths.
SITES_AVAILABLE="/etc/nginx/sites-available"
SITES_ENABLED="/etc/nginx/sites-enabled"
CONFIG_PERMISSIONS=777

config_available_path() {
    printf '%s/%s' "$SITES_AVAILABLE" "$1"
}

config_enabled_path() {
    printf '%s/%s' "$SITES_ENABLED" "$1"
}

restart_nginx() {
    sudo systemctl restart nginx
}
