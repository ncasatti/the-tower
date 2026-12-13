#!/usr/bin/env bash
# Lock the session with Noctalia's lockscreen (CTRL+ALT+L).
# Noctalia authenticates through the existing `login` PAM service; hyprlock has
# no PAM service on these hosts, so it is kept in the repo but not used.
# Without a running Noctalia, ask logind: whatever answers its Lock signal locks.

if pgrep -x noctalia >/dev/null; then
  noctalia msg session lock
else
  loginctl lock-session
fi
