#!/bin/bash

# Function to edit a configuration file
edit_config() {
    local config=$1
    local available_path
    local editor

    available_path=$(config_available_path "$config")
    if [ ! -e "$available_path" ]; then
        echo -e "${RED}Configuration $config does not exist in sites-available.${RESET}"
        return 1
    fi

    editor=${VISUAL:-${EDITOR:-nano}}
    if command -v "$editor" >/dev/null 2>&1; then
        "$editor" "$available_path"
    else
        nano "$available_path"
    fi

    restart_nginx
    echo "Restarted nginx"
    echo -e "\n"
}
