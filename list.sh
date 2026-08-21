#!/bin/bash

collect_configs() {
    mapfile -t enabled_configs < <(
        find "$SITES_ENABLED" -maxdepth 1 -mindepth 1 -printf '%f\n' 2>/dev/null | sort
    )

    mapfile -t available_configs < <(
        find "$SITES_AVAILABLE" -maxdepth 1 \( -type f -o -type l \) -printf '%f\n' 2>/dev/null | sort
    )
}

classify_configs() {
    local_configs=()
    test_configs=()
    other_configs=()
    all_configs=()

    for config in "${available_configs[@]}"; do
        case "$config" in
            *.local)
                local_configs+=("$config")
                ;;
            *.test)
                test_configs+=("$config")
                ;;
            *)
                other_configs+=("$config")
                ;;
        esac
    done

    all_configs=("${local_configs[@]}" "${test_configs[@]}" "${other_configs[@]}")
}

build_index_map() {
    declare -gA config_index_map=()
    local idx=1
    for config in "${all_configs[@]}"; do
        config_index_map["$config"]=$idx
        ((idx++))
    done
}

is_enabled_config() {
    [ -e "$(config_enabled_path "$1")" ]
}

format_entry() {
    local index=$1
    local config=$2
    local enabled=$3
    local marker="[OFF]"
    local marker_color="$RED"

    if [ "$enabled" = "1" ]; then
        marker="[ON ]"
        marker_color="$GREEN"
    fi

    printf "%4s %b%-5s%b %s" "$index." "$marker_color" "$marker" "$RESET" "$config"
}

build_category_lines() {
    local source_name=$1
    local target_name=$2
    local -n source_ref="$source_name"
    local -n target_ref="$target_name"
    target_ref=()

    for config in "${source_ref[@]}"; do
        local index="${config_index_map[$config]}"
        local enabled=0
        is_enabled_config "$config" && enabled=1
        target_ref+=("$(format_entry "$index" "$config" "$enabled")")
    done
}

print_header() {
    local enabled_count=${#enabled_configs[@]}
    local available_count=${#available_configs[@]}
    local disabled_count=$((available_count - enabled_count))

    echo -e "${BOLD}${CYAN}Nginx Configuration Manager${RESET}"
    echo -e "${GRAY}Available configs grouped by suffix: .local | .test | other${RESET}"
    echo -e "${GRAY}Total: ${available_count}  Enabled: ${enabled_count}  Disabled: ${disabled_count}${RESET}"
    echo
}

print_quick_help() {
    echo -e "${DIM}${GRAY}How to use:${RESET}"
    echo -e "${DIM}${GRAY}  - Pick the number shown at the left of a config name${RESET}"
    echo -e "${DIM}${GRAY}  - Use ${GREEN}e${RESET}${DIM}${GRAY} to enable, ${YELLOW}d${RESET}${DIM}${GRAY} to disable, ${CYAN}ed${RESET}${DIM}${GRAY} to edit, ${YELLOW}r${RESET}${DIM}${GRAY} to remove${RESET}"
    echo -e "${DIM}${GRAY}  - Use ${GREEN}a${RESET}${DIM}${GRAY} to add a new config, or ${YELLOW}0${RESET}${DIM}${GRAY} to exit${RESET}"
    echo
}

print_grid() {
    local left_name=$1
    local middle_name=$2
    local right_name=$3
    local -n left_block="$left_name"
    local -n middle_block="$middle_name"
    local -n right_block="$right_name"

    local col_width=54
    local gutter="        "
    local header_local
    local header_test
    local header_other
    local rule_local
    local rule_test
    local rule_other

    header_local=$(printf '%b' "${BLUE}${BOLD}LOCAL (${#local_configs[@]})${RESET}")
    header_test=$(printf '%b' "${MAGENTA}${BOLD}TEST (${#test_configs[@]})${RESET}")
    header_other=$(printf '%b' "${YELLOW}${BOLD}OTHER (${#other_configs[@]})${RESET}")
    rule_local=$(printf '%b' "${GRAY}------------------------${RESET}")
    rule_test=$(printf '%b' "${GRAY}------------------------${RESET}")
    rule_other=$(printf '%b' "${GRAY}------------------------${RESET}")

    printf "%-${col_width}s%s%-${col_width}s%s%-${col_width}s\n" "$header_local" "$gutter" "$header_test" "$gutter" "$header_other"
    printf "%-${col_width}s%s%-${col_width}s%s%-${col_width}s\n" \
        "$rule_local" \
        "$gutter" \
        "$rule_test" \
        "$gutter" \
        "$rule_other"

    local max_rows=${#left_block[@]}
    if [ ${#middle_block[@]} -gt "$max_rows" ]; then
        max_rows=${#middle_block[@]}
    fi
    if [ ${#right_block[@]} -gt "$max_rows" ]; then
        max_rows=${#right_block[@]}
    fi

    local row
    for ((row=0; row<max_rows; row++)); do
        printf "%-${col_width}s%s%-${col_width}s%s%-${col_width}s\n" \
            "${left_block[row]:-}" \
            "$gutter" \
            "${middle_block[row]:-}" \
            "$gutter" \
            "${right_block[row]:-}"
    done
}

list_configs() {
    collect_configs
    classify_configs
    build_index_map

    local local_lines=()
    local test_lines=()
    local other_lines=()

    build_category_lines local_configs local_lines
    build_category_lines test_configs test_lines
    build_category_lines other_configs other_lines

    print_header
    print_grid local_lines test_lines other_lines
    print_quick_help

    echo
    echo -e "${GREEN}a${RESET}. Add a new configuration"
    echo
}
