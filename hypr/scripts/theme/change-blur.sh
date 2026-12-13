#!/usr/bin/env bash
# /* ---- 💫 https://github.com/JaKooLit 💫 ---- */  ##
# Script for changing blurs on the fly
# Works under Lua (hyprctl eval hl.config) and hyprlang (hyprctl keyword),
# see lib/hyprctl-compat.sh.

# shellcheck source=../lib/hyprctl-compat.sh
source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../lib/hyprctl-compat.sh"

notif="$HOME/.config/swaync/images/bell.png"
scripts="$HOME/.config/hypr/new-scripts"

PASSES=$(hyprctl -j getoption decoration:blur:passes | jq ".int")

# Cycle 0 -> 2 -> 3 -> 4 -> 5 -> 6 -> 0
case "${PASSES}" in
0) NEXT=2 ;;
2) NEXT=3 ;;
3) NEXT=4 ;;
4) NEXT=5 ;;
5) NEXT=6 ;;
6) NEXT=0 ;;
*) exit 0 ;;
esac

hypr_set decoration:blur:size 0
hypr_set decoration:blur:passes "$NEXT"
notify-send -e -u low -i "$notif" "Passes: $NEXT"
