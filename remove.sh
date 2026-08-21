#!/bin/bash

# Function to remove a disabled configuration
remove_config() {
    local config=$1
    local available_path
    local enabled_path

    available_path=$(config_available_path "$config")
    enabled_path=$(config_enabled_path "$config")

    if [ -e "$enabled_path" ]; then
        echo -e "${RED}Disable $config before removing it.${RESET}"
        echo -e "\n"
        return 1
    fi

    if [ ! -e "$available_path" ]; then
        echo -e "${YELLOW}Configuration $config is already removed.${RESET}"
        echo -e "\n"
        return 0
    fi

    sudo unlink "$available_path"
    echo -e "${YELLOW}Removed configuration $config.${NC}"
    echo -e "\n"
}
