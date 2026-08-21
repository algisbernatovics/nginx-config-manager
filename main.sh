#!/bin/bash

SELF_HOME="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

source "$SELF_HOME/config.sh"
source "$SELF_HOME/list.sh"
source "$SELF_HOME/enable.sh"
source "$SELF_HOME/disable.sh"
source "$SELF_HOME/edit.sh"
source "$SELF_HOME/remove.sh"
source "$SELF_HOME/add.sh"

while true; do
    if [ -t 1 ]; then
        clear
    fi
    list_configs
    source "$SELF_HOME/choice.sh"
done
