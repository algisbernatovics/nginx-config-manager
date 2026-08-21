#!/bin/bash

# Function to enable a configuration
enable_config() {
    local config=$1
    local available_path
    local enabled_path

    available_path=$(config_available_path "$config")
    enabled_path=$(config_enabled_path "$config")

    if [ ! -e "$available_path" ]; then
        echo -e "${RED}Configuration $config does not exist in sites-available.${RESET}"
        return 1
    fi

    sudo ln -sfn "$available_path" "$enabled_path"
    restart_nginx
    echo -e "${GREEN}Enabled configuration $config.${NC}"
    echo -e "${GREEN}Restarted Nginx.${NC}"
    echo -e "\n"
}
