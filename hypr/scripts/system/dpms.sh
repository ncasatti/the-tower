#!/usr/bin/env bash
# dpms.sh on|off - turn monitors on/off under both config providers.
# Used by hypridle.conf (after_sleep_cmd). Lua: hyprctl dispatch 'hl.dsp.dpms(...)';
# hyprlang: hyprctl dispatch dpms <on|off>. See lib/hyprctl-compat.sh.

# shellcheck source=../lib/hyprctl-compat.sh
source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../lib/hyprctl-compat.sh"

case "${1:-on}" in
on) hypr_dispatch_lua 'hl.dsp.dpms({ action = "enable" })' dpms on ;;
off) hypr_dispatch_lua 'hl.dsp.dpms({ action = "disable" })' dpms off ;;
*)
    echo "usage: ${0##*/} on|off" >&2
    exit 2
    ;;
esac
