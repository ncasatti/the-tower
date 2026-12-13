#!/usr/bin/env bash
# /* ---- 💫 https://github.com/JaKooLit 💫 ---- */  ##
# Game Mode. Turning off all animations

# shellcheck source=../lib/hyprctl-compat.sh
source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../lib/hyprctl-compat.sh"

notif="$HOME/.config/swaync/images/bell.png"
SCRIPTSDIR="$HOME/.config/hypr/scripts"


HYPRGAMEMODE=$(hypr_getopt animations:enabled)
if [ "$HYPRGAMEMODE" = 1 ] ; then
    # hyprlang: one --batch of keywords. Lua: one hl.config table (the shadow
    # toggle lives in decoration.shadow.enabled there; drop_shadow is gone).
    hypr_apply 'hl.config({
        animations = { enabled = false },
        decoration = { shadow = { enabled = false }, blur = { passes = 0 }, rounding = 0 },
        general = { gaps_in = 0, gaps_out = 0, border_size = 1 },
    })' --batch "\
        keyword animations:enabled 0;\
        keyword decoration:drop_shadow 0;\
        keyword decoration:blur:passes 0;\
        keyword general:gaps_in 0;\
        keyword general:gaps_out 0;\
        keyword general:border_size 1;\
        keyword decoration:rounding 0"
    swww kill 
    notify-send -e -u low -i "$notif" "gamemode enabled. All animations off"
    exit
else
	swww-daemon --format xrgb && swww img "$HOME/.cache/hypr/current-wallpaper" &
#	sleep 0.1
#	${SCRIPTSDIR}/theme/wallpaper-colors.sh
# sleep 0.5
	${SCRIPTSDIR}/settings/refresh.sh	 
    notify-send -e -u normal -i "$notif" "gamemode disabled. All animations normal"
    exit
fi
hyprctl reload
