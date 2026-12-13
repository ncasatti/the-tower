#!/usr/bin/env bash
# /* ---- 💫 https://github.com/JaKooLit 💫 ---- */  ##
# For disabling touchpad.
# hyprlang: sets the $TOUCHPAD_ENABLED variable of laptop.conf.
# Lua: re-declares the device (hl.device) with `enabled` flipped; TOUCHPAD_DEVICE
# must match Touchpad_Device in hypr/configs/laptop.lua.
# use hyprctl devices to get your system touchpad device name
# source https://github.com/hyprwm/Hyprland/discussions/4283?sort=new#discussioncomment-8648109

# shellcheck source=../lib/hyprctl-compat.sh
source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../lib/hyprctl-compat.sh"

notif="$HOME/.config/swaync/images/bell.png"
TOUCHPAD_DEVICE="${TOUCHPAD_DEVICE:-asue1209:00-04f3:319f-touchpad}"

export STATUS_FILE="$XDG_RUNTIME_DIR/touchpad.status"

set_touchpad() { # $1 = true|false
    hypr_apply "hl.device({ name = \"$TOUCHPAD_DEVICE\", enabled = $1 })" \
        keyword '$TOUCHPAD_ENABLED' "$1" -r
}

enable_touchpad() {
    printf "true" >"$STATUS_FILE"
    notify-send -u low -i $notif  "Enabling touchpad"
    set_touchpad true
}

disable_touchpad() {
    printf "false" >"$STATUS_FILE"
    notify-send -u low -i $notif "Disabling touchpad"
    set_touchpad false
}

if ! [ -f "$STATUS_FILE" ]; then
  enable_touchpad
else
  if [ $(cat "$STATUS_FILE") = "true" ]; then
    disable_touchpad
  elif [ $(cat "$STATUS_FILE") = "false" ]; then
    enable_touchpad
  fi
fi
