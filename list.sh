#!/bin/bash

# Populated by collect_configs / build_enabled_set
declare -gA enabled_set=()

collect_configs() {
    mapfile -t enabled_configs < <(
        find "$SITES_ENABLED" -maxdepth 1 -mindepth 1 -printf '%f\n' 2>/dev/null | sort
    )

    mapfile -t available_configs < <(
        find "$SITES_AVAILABLE" -maxdepth 1 \( -type f -o -type l \) -printf '%f\n' 2>/dev/null | sort
    )

    enabled_set=()
    local cfg
    for cfg in "${enabled_configs[@]}"; do
        enabled_set["$cfg"]=1
    done
}

classify_configs() {
    local_configs=()
    test_configs=()
    docker_configs=()
    legacy_configs=()
    other_configs=()
    all_configs=()

    for config in "${available_configs[@]}"; do
        case "$config" in
            *.local)  local_configs+=("$config") ;;
            *.test)   test_configs+=("$config") ;;
            *.docker) docker_configs+=("$config") ;;
            *.legacy) legacy_configs+=("$config") ;;
            *)        other_configs+=("$config") ;;
        esac
    done

    all_configs=("${local_configs[@]}" "${test_configs[@]}" "${docker_configs[@]}" "${legacy_configs[@]}" "${other_configs[@]}")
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
    [[ -n "${enabled_set[$1]+x}" ]]
}

# Plain text row — fixed-width status tag, ASCII truncation.
format_entry_plain() {
    local index=$1
    local config=$2
    local enabled=$3
    local name_max=$4
    local tag name="$config"

    if [ "$enabled" = "1" ]; then
        tag='[ON ]'
    else
        tag='[OFF]'
    fi

    if ((${#name} > name_max)); then
        name="${name:0:name_max - 3}..."
    fi

    # %-5s tag: [ON ] and [OFF] are both 5 columns wide
    printf "%4s %-5s %s" "${index}." "$tag" "$name"
}

# Color status tag only (same 5-column width for ON/OFF).
colorize_marker() {
    local line=$1
    local enabled=$2

    if [ "$enabled" = "1" ]; then
        line="${line/\[ON \]/${GREEN}[ON ]${RESET}}"
    else
        line="${line/\[OFF]/${RED}[OFF]${RESET}}"
    fi
    printf '%b' "$line"
}

build_category_lines() {
    local source_name=$1
    local target_name=$2
    local name_max=$3
    local -n source_ref="$source_name"
    local -n target_ref="$target_name"
    target_ref=()

    local config index enabled
    for config in "${source_ref[@]}"; do
        index="${config_index_map[$config]}"
        enabled=0
        is_enabled_config "$config" && enabled=1
        target_ref+=("$(format_entry_plain "$index" "$config" "$enabled" "$name_max")|$enabled")
    done
}

# Layout: 4 columns, wide gutter between them.
GRID_GUTTER='              '
GRID_COLS=5
GRID_MIN_COL_WIDTH=34

compute_grid_layout() {
    local term_cols gutter_len total_gutter
    term_cols="$(tput cols 2>/dev/null || echo 180)"
    gutter_len=${#GRID_GUTTER}
    total_gutter=$(( gutter_len * (GRID_COLS - 1) ))
    col_width=$(( (term_cols - total_gutter) / GRID_COLS ))
    if [ "$col_width" -lt "$GRID_MIN_COL_WIDTH" ]; then
        col_width=$GRID_MIN_COL_WIDTH
    fi
    name_max=$((col_width - 11))
    if [ "$name_max" -lt 12 ]; then
        name_max=12
    fi
}

print_cell() {
    local cell=$1
    local col_width=$2
    local plain enabled padded

    plain="${cell%%|*}"
    enabled="${cell##*|}"

    if [ -z "$plain" ]; then
        printf '%*s' "$col_width" ''
        return
    fi

    padded="$(printf "%-${col_width}s" "$plain")"
    colorize_marker "$padded" "$enabled"
}

make_rule() {
    local width=$1
    local i rule=""
    for ((i=0; i<width; i++)); do
        rule+='─'
    done
    printf '%s' "$rule"
}

print_hdr_cell() {
    local text=$1
    local col_width=$2
    local color=$3
    local padded

    padded="$(printf "%-${col_width}s" "$text")"
    printf '%b%s%b' "$color" "$padded" "$RESET"
}

print_header() {
    local enabled_count=${#enabled_configs[@]}
    local available_count=${#available_configs[@]}
    local disabled_count=$((available_count - enabled_count))

    echo -e "${BOLD}${CYAN}Nginx Configuration Manager${RESET}"
    echo -e "${GRAY}Available configs grouped by suffix: .local | .test | .docker | .legacy | other${RESET}"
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
    local col1_name=$1
    local col2_name=$2
    local col3_name=$3
    local col4_name=$4
    local col5_name=$5
    local -n col1_block="$col1_name"
    local -n col2_block="$col2_name"
    local -n col3_block="$col3_name"
    local -n col4_block="$col4_name"
    local -n col5_block="$col5_name"

    local rule
    compute_grid_layout

    local hdr_local hdr_test hdr_docker hdr_legacy hdr_other
    hdr_local="$(printf 'LOCAL (%d)' "${#local_configs[@]}")"
    hdr_test="$(printf 'TEST (%d)' "${#test_configs[@]}")"
    hdr_docker="$(printf 'DOCKER (%d)' "${#docker_configs[@]}")"
    hdr_legacy="$(printf 'LEGACY (%d)' "${#legacy_configs[@]}")"
    hdr_other="$(printf 'OTHER (%d)' "${#other_configs[@]}")"

    print_hdr_cell "$hdr_local" "$col_width" "$BLUE$BOLD"
    printf '%s' "$GRID_GUTTER"
    print_hdr_cell "$hdr_test" "$col_width" "$MAGENTA$BOLD"
    printf '%s' "$GRID_GUTTER"
    print_hdr_cell "$hdr_docker" "$col_width" "$YELLOW$BOLD"
    printf '%s' "$GRID_GUTTER"
    print_hdr_cell "$hdr_legacy" "$col_width" "$CYAN$BOLD"
    printf '%s' "$GRID_GUTTER"
    print_hdr_cell "$hdr_other" "$col_width" "$GRAY$BOLD"
    echo

    rule="$(make_rule "$col_width")"
    print_hdr_cell "$rule" "$col_width" "$GRAY"
    printf '%s' "$GRID_GUTTER"
    print_hdr_cell "$rule" "$col_width" "$GRAY"
    printf '%s' "$GRID_GUTTER"
    print_hdr_cell "$rule" "$col_width" "$GRAY"
    printf '%s' "$GRID_GUTTER"
    print_hdr_cell "$rule" "$col_width" "$GRAY"
    printf '%s' "$GRID_GUTTER"
    print_hdr_cell "$rule" "$col_width" "$GRAY"
    echo

    local max_rows=${#col1_block[@]}
    if [ ${#col2_block[@]} -gt "$max_rows" ]; then max_rows=${#col2_block[@]}; fi
    if [ ${#col3_block[@]} -gt "$max_rows" ]; then max_rows=${#col3_block[@]}; fi
    if [ ${#col4_block[@]} -gt "$max_rows" ]; then max_rows=${#col4_block[@]}; fi
    if [ ${#col5_block[@]} -gt "$max_rows" ]; then max_rows=${#col5_block[@]}; fi

    local row
    for ((row=0; row<max_rows; row++)); do
        print_cell "${col1_block[row]:-|0}" "$col_width"
        printf '%s' "$GRID_GUTTER"
        print_cell "${col2_block[row]:-|0}" "$col_width"
        printf '%s' "$GRID_GUTTER"
        print_cell "${col3_block[row]:-|0}" "$col_width"
        printf '%s' "$GRID_GUTTER"
        print_cell "${col4_block[row]:-|0}" "$col_width"
        printf '%s' "$GRID_GUTTER"
        print_cell "${col5_block[row]:-|0}" "$col_width"
        echo
    done
}

list_configs() {
    collect_configs
    classify_configs
    build_index_map

    compute_grid_layout

    local local_lines=()
    local test_lines=()
    local docker_lines=()
    local legacy_lines=()
    local other_lines=()

    build_category_lines local_configs local_lines "$name_max"
    build_category_lines test_configs test_lines "$name_max"
    build_category_lines docker_configs docker_lines "$name_max"
    build_category_lines legacy_configs legacy_lines "$name_max"
    build_category_lines other_configs other_lines "$name_max"

    print_header
    print_grid local_lines test_lines docker_lines legacy_lines other_lines
    print_quick_help

    echo
    echo -e "${GREEN}a${RESET}. Add a new configuration"
    echo
}
