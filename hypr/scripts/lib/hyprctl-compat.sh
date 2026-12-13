#!/usr/bin/env bash
# hyprctl-compat.sh - make live-change scripts work under BOTH Hyprland config
# providers (Lua, and the hyprlang rollback). Source it; do not execute it.
#
#   source "$HOME/.config/hypr/scripts/lib/hyprctl-compat.sh"
#
# Why: under the Lua config manager (Hyprland >= 0.55) `hyprctl keyword` is
# rejected ("keyword can't work with non-legacy parsers. Use eval."), `hyprctl
# eval '<lua>'` applies Lua until the next reload, and `hyprctl dispatch` takes
# ONE Lua expression (the classic `dispatch dpms on` fails silently). Under
# hyprlang it is the other way round (`eval` prints "eval is only supported with
# the lua config manager" and exits 0).
# Source: Hyprland v0.56.2 src/debug/HyprCtl.cpp (evalRequest, dispatchRequest,
# dispatchKeyword). `getoption` works on both and accepts the `section:key`
# form on both (Lua manager maps ':' -> '.' and '-' -> '_'), so it needs no
# wrapper except for bool normalisation (hypr_getopt).
#
# Functions:
#   hypr_provider                    prints "lua" or "hyprlang" (cached in
#                                    HYPR_PROVIDER; `hyprctl status -j |
#                                    jq -r .configProvider`; hyprlang if the
#                                    query fails or jq is missing).
#   hypr_apply '<lua>' <hyprctl args...>
#                                    lua: `hyprctl eval '<lua>'`
#                                    hyprlang: `hyprctl <hyprctl args...>`
#   hypr_set <section:key> <value> [lua-value]
#                                    set a config option. hyprlang:
#                                    `hyprctl keyword <key> <value>`; lua:
#                                    `hyprctl eval 'hl.config({ s = { k = V } })'`
#                                    with V = [lua-value] or <value> typed as a
#                                    Lua literal (true/false/number bare, else a
#                                    quoted string). Pass lua-value when the
#                                    hyprlang form differs (e.g. 0 -> false).
#   hypr_dispatch_lua '<lua-expr>' <classic dispatcher args...>
#                                    lua: `hyprctl dispatch '<lua-expr>'`
#                                    hyprlang: `hyprctl dispatch <classic args>`
#   hypr_getopt <section:key>        value of a config option, bool normalised
#                                    to 1/0 ("int: 1" / "bool: true" -> 1).
#
# HYPRCTL may point at an alternate binary (tests); default: hyprctl.

: "${HYPRCTL:=hyprctl}"

# Sets HYPR_PROVIDER in the CURRENT shell (a $(...) call would lose the cache).
_hypr_detect() {
    if [ -z "${HYPR_PROVIDER:-}" ]; then
        HYPR_PROVIDER=$("$HYPRCTL" status -j 2>/dev/null | jq -r '.configProvider // empty' 2>/dev/null)
        [ "$HYPR_PROVIDER" = "lua" ] || HYPR_PROVIDER=hyprlang
    fi
}

hypr_provider() {
    _hypr_detect
    printf '%s\n' "$HYPR_PROVIDER"
}

# Quote a string as a Lua string literal.
hypr_lua_quote() {
    local s=${1//\\/\\\\}
    s=${s//\"/\\\"}
    printf '"%s"' "$s"
}

# Type a value as a Lua literal: true/false/number bare, anything else quoted.
hypr_lua_literal() {
    if [[ $1 =~ ^(true|false|-?[0-9]+(\.[0-9]+)?)$ ]]; then
        printf '%s' "$1"
    else
        hypr_lua_quote "$1"
    fi
}

hypr_apply() {
    local lua=$1
    shift
    _hypr_detect
    if [ "$HYPR_PROVIDER" = lua ]; then
        "$HYPRCTL" eval "$lua"
    else
        "$HYPRCTL" "$@"
    fi
}

hypr_set() {
    local key=$1 value=$2 lua_value=${3-} part lua_key open="" close="" literal
    local -a parts
    IFS=: read -r -a parts <<<"$key"
    for part in "${parts[@]}"; do
        lua_key=${part//-/_}
        open+="$lua_key = { "
        close+=" }"
    done
    # innermost "k = { " must become "k = V": strip the last " = { " pair.
    if [ -n "$lua_value" ]; then literal=$lua_value; else literal=$(hypr_lua_literal "$value"); fi
    open=${open%" = { "}
    close=${close% \}}
    hypr_apply "hl.config({ ${open} = ${literal}${close} })" keyword "$key" "$value"
}

hypr_dispatch_lua() {
    local lua=$1
    shift
    _hypr_detect
    if [ "$HYPR_PROVIDER" = lua ]; then
        "$HYPRCTL" dispatch "$lua"
    else
        "$HYPRCTL" dispatch "$@"
    fi
}

hypr_getopt() {
    local v
    v=$("$HYPRCTL" getoption "$1" 2>/dev/null | awk 'NR==1{print $2}')
    case "$v" in
    true) v=1 ;;
    false) v=0 ;;
    esac
    printf '%s\n' "$v"
}
