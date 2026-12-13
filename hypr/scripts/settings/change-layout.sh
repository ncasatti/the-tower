#!/usr/bin/env bash
# /* ---- 💫 https://github.com/JaKooLit 💫 ---- */  ##
# for changing Hyprland Layouts (hy3, Dwindle, or Master) on the fly
# Works under Lua (hyprctl eval hl.config/hl.unbind/hl.bind) and hyprlang
# (hyprctl keyword), see lib/hyprctl-compat.sh.

# shellcheck source=../lib/hyprctl-compat.sh
source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../lib/hyprctl-compat.sh"

notif="$HOME/.config/swaync/images/bell.png"

LAYOUT=$(hyprctl -j getoption general:layout | jq '.str' | sed 's/"//g')

# unbind <hyprlang keys> <lua keys>
unbind() { hypr_apply "hl.unbind(\"$2\")" keyword unbind "$1"; }
# bind <hyprlang spec> <lua keys> <lua dispatcher>
bind() { hypr_apply "hl.bind(\"$2\", $3)" keyword bind "$1"; }

case $LAYOUT in
"hy3")
	hypr_set general:layout dwindle
	unbind SUPER,J "SUPER + J"
	unbind SUPER,K "SUPER + K"
	bind SUPER,J,cyclenext "SUPER + J" 'hl.dsp.window.cycle_next()'
	bind SUPER,K,cyclenext,prev "SUPER + K" 'hl.dsp.window.cycle_next({ next = false })'
	bind SUPER,O,togglesplit "SUPER + O" 'hl.dsp.layout("togglesplit")'
  notify-send -e -u low -i "$notif" "Dwindle Layout"
	;;
"dwindle")
	hypr_set general:layout master
	unbind SUPER,J "SUPER + J"
	unbind SUPER,K "SUPER + K"
	unbind SUPER,O "SUPER + O"
	bind SUPER,J,layoutmsg,cyclenext "SUPER + J" 'hl.dsp.layout("cyclenext")'
	bind SUPER,K,layoutmsg,cycleprev "SUPER + K" 'hl.dsp.layout("cycleprev")'
  notify-send -e -u low -i "$notif" "Master Layout"
	;;
"master")
	hypr_set general:layout hy3
	unbind SUPER,J "SUPER + J"
	unbind SUPER,K "SUPER + K"
	unbind SUPER,O "SUPER + O"
  notify-send -e -u low -i "$notif" "hy3 Layout"
	;;
*) ;;

esac
