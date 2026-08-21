get_user_choice() {
    while true; do
        read -p "Select a configuration number, a to add, or 0 to exit: " CHOICE

        # Check if the choice is valid
        if [[ "$CHOICE" =~ ^[0-9]+$ ]] && [ "$CHOICE" -ge 0 ]; then
            echo "$CHOICE"
            return
        elif [ "$CHOICE" = "a" ]; then
            echo "$CHOICE"
            return
        else
            echo -e "Invalid choice.\nEnter a positive number, 0 to exit, or a to add a new configuration."
        fi
    done
}

CHOICE=$(get_user_choice)

# Process selection
if [ "$CHOICE" = "0" ]; then
    echo "Exiting."
    exit 0
elif [ "$CHOICE" = "a" ]; then
    # Prompt for the name of the new configuration file
    read -p "Enter the name of the new configuration file: " NEW_CONFIG
    add_config "$NEW_CONFIG"
    exit 0
fi

if [ "${#all_configs[@]}" -eq 0 ]; then
    echo -e "${YELLOW}No configurations available.${RESET}"
    exit 0
fi

if [ "$CHOICE" -lt 1 ] || [ "$CHOICE" -gt "${#all_configs[@]}" ]; then
    echo -e "${RED}Invalid selection.${RESET}"
    exit 1
fi

selected_config="${all_configs[$((CHOICE - 1))]}"

# Check if the selected configuration is enabled or available and take appropriate action
if is_enabled_config "$selected_config"; then
    # Configuration is enabled, prompt to disable or edit
    while true; do
        echo -e "\n${GREEN}Configuration $selected_config is enabled.${RESET}\n"
        echo -e "  ${CYAN}ed${RESET}  Edit it"
        echo -e "  ${YELLOW}d${RESET}   Disable it"
        read -p "Action (ed/d): " ACTION
           echo -e "\n"
        if [[ "$ACTION" == "d" ]]; then
            disable_config "$selected_config"
            break
        elif [[ "$ACTION" == "ed" ]]; then
            edit_config "$selected_config"
            break
        elif [ "$ACTION" = "0" ]; then
        echo "Exiting."
        exit 0
        else
            echo -e "Invalid action. Please enter 'd' to disable or 'ed' to edit.\n"
        fi
    done
else
    # Configuration is available, prompt to enable, edit, or remove
    while true; do
        echo -e "\n${MAGENTA}Configuration $selected_config is available.${RESET}\n"
        echo -e "  ${CYAN}ed${RESET}  Edit it"
        echo -e "  ${YELLOW}r${RESET}   Remove it"
        echo -e "  ${GREEN}e${RESET}   Enable it"
        read -p "Action (ed/r/e): " ACTION
        echo -e "\n"
        if [[ "$ACTION" == "e" ]]; then
            enable_config "$selected_config"
            break
        elif [[ "$ACTION" == "ed" ]]; then
            edit_config "$selected_config"
            break
        elif [[ "$ACTION" == "r" ]]; then
            remove_config "$selected_config"
            break
        elif [ "$ACTION" = "0" ]; then
        echo "Exiting."
        exit 0
        else
            echo -e "Invalid action. Please enter 'e' to enable, 'ed' to edit, or 'r' to remove.\n"
        fi
    done
fi
