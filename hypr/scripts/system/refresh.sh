#!/usr/bin/env bash
# /* ---- 💫 https://github.com/JaKooLit 💫 ---- */  ##
# Refresh: Noctalia config, rainbow borders, hyprshade.
# Noctalia replaced waybar/rofi/swaync/ags (started from hypr/configs/startup.lua),
# so there is nothing to kill and relaunch any more: the shell reloads its config
# in place (`noctalia msg config-reload`).

SCRIPTSDIR=$HOME/.config/hypr/scripts

# Define file_exists function
file_exists() {
    if [ -e "$1" ]; then
        return 0  # File exists
    else
        return 1  # File does not exist
    fi
}

# Reload the running Noctalia instance (no-op if it is not running)
if command -v noctalia >/dev/null 2>&1; then
    noctalia msg config-reload >/dev/null 2>&1
fi

# Relaunching rainbow borders if the script exists
if file_exists "${SCRIPTSDIR}/theme/rainbow-borders.sh"; then
    ${SCRIPTSDIR}/theme/rainbow-borders.sh &
fi

hyprshade toggle blue-light-vibrance-reading

exit 0
