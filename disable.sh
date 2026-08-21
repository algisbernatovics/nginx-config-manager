#!/bin/bash

# Function to disable a configuration
disable_config() {
    local config=$1
    local enabled_path

    enabled_path=$(config_enabled_path "$config")

    if [ ! -e "$enabled_path" ]; then
        echo -e "${YELLOW}Configuration $config is already disabled.${RESET}"
        echo -e "\n"
        return 0
    fi

    sudo unlink "$enabled_path"
    restart_nginx
    echo -e "${YELLOW}Disabled configuration $config.${NC}"
    echo -e "\n"
}
