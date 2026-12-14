# Hyprland Configuration

Hyprland (Wayland tiling compositor) for the NixOS hosts `main`, `notebook` and `server`, written in **Lua** and managed by Home Manager. The shell (bar, launcher, notifications, wallpaper picker) is **Noctalia v5**.

## Overview

- **Compositor:** Hyprland, Lua config (`hyprland.lua`); the old hyprlang `hyprland.conf` tree is removed (rollback = previous NixOS generation)
- **Shell:** Noctalia v5, base config in `nix/home/noctalia.nix`, started from `configs/startup.lua:41`
- **Origin:** Heavily customized from JaKooLit's Hyprland dotfiles
- **Management:** Home Manager symlinks `~/.the-grid/the-tower/hypr/` to `~/.config/hypr/`
- **Keyboard Layout:** Colemak (movement: n=left, i=right, u=up, e=down)

## Lua layout

Hyprland loads `hyprland.lua` (the `.conf` tree is gone; `hyprlock.conf` and `hypridle.conf` stay hyprlang). It `require`s one module per area, relative to `~/.config/hypr`, in this order (`hyprland.lua:8-22`):

| Module | Purpose |
|--------|---------|
| `configs/settings.lua` | Input, animations, decorations, layout (`layout = "hy3"`, `settings.lua:88`) |
| `configs/monitors_local.lua` | Per-host monitors, optional (symlink to `configs/hosts/<host>.lua`) |
| `configs/workspaces.lua` | Workspace rules |
| `configs/windows.lua` | Window and layer rules, opacity, floating |
| `configs/env.lua` | GPU-agnostic environment variables (NVIDIA ones live in `nix/hosts/main/nvidia.nix`) |
| `configs/startup.lua` | Autostart (`hl.on("hyprland.start", ...)`) |
| `configs/laptop.lua` | Laptop binds (brightness, touchpad, lid) |
| `configs/keybinds.lua` | Keyboard shortcuts (Colemak) |
| `configs/plugins.lua` | Required first by `settings.lua:5`: loads `nix/plugins.lua` (hy3 store path) under `pcall` |
| `configs/colors.lua` | Required by `settings.lua:13`: wallust palette, neutral fallback until wallust has run |
| `configs/hy3.lua` | Required by `settings.lua:16`: hy3 options, skipped until the plugin is loaded |
| `configs/util.lua` | Helpers: `util.home`, `util.scripts`, `optional_module`, `optional_file` |

Last, `hyprland.lua:29` loads `~/.config/hypr-host.lua` (per-host tweaks; wins over the shared modules).

### Adding a bind, rule or startup entry

```lua
-- keybinds.lua: bind (options go last)
hl.bind(super .. " + T", hl.dsp.exec_cmd(term))
hl.bind(mod .. " + CTRL + n", hl.dsp.window.resize({ x = -100, y = 0, relative = true }), { repeating = true })

-- windows.lua:23: window rule (layer rules: hl.layer_rule({ match = { namespace = "rofi" }, blur = true }))
hl.window_rule({ name = "whatsapp-opacity", match = { class = "[Ww]hats[Dd]esk" }, opacity = opacity9 })

-- startup.lua: inside the hyprland.start callback, in execution order
hl.exec_cmd("nm-applet --indicator &")
```

### Per-host and generated files

| File in `~/.config` | Comes from | Written by |
|---------------------|------------|------------|
| `hypr/configs/monitors_local.lua` | `hypr/configs/hosts/{main,notebook,server}.lua` | symlink in `nix/hosts/<host>/home.nix` |
| `hypr-host.lua` | empty default `nix/home/dotfiles.nix:60`; server override (Intel VA-API) in `nix/hosts/server/home.nix` | Home Manager |
| `hypr/nix/plugins.lua` | `hl.plugin.load("<store>/lib/libhy3.so")` | `nix/home/activation.nix:23` |
| `~/.cache/hypr/wallust/wallust-hyprland.lua` | `wallust/templates/colors-hyprland.lua` | wallust (`wallust/wallust.toml:41-42`) |

### hy3 plugin: two passes

`hl.plugin.load()` only queues the plugin. Hyprland loads it after the first pass and re-runs the whole config. On pass one `hl.plugin.hy3` is nil and `plugin.hy3.*` keys would raise "unknown config key"; on pass two both exist. So `hy3.lua:18` returns early without the plugin and `keybinds.lua` wraps hy3 binds in `hy3_bind()`. Guard any new hy3 option or bind the same way.

## Key Modifiers

Locals at the top of `configs/keybinds.lua`:

| Modifier | Binding | Purpose |
|----------|---------|---------|
| `mod` | ALT | Navigation, window management |
| `super` | SUPER | App launches, special functions |
| `ctrl_alt` | CTRL + ALT | System functions |
| `mod_shift` | ALT + SHIFT | Window manipulation |

Workspaces use key codes (`code:10`..`code:19`), so they work on any keyboard layout.

## Noctalia

| Bind | Does |
|------|------|
| `ALT + SPACE` | Launcher: apps, `/emo` emoji, `/calc` calculator, `/wall` wallpapers |
| `CTRL + ALT + V` | Clipboard history |
| `CTRL + ALT + W` | Wallpaper picker |
| `CTRL + ALT + B` | Toggle the bar |
| `CTRL + ALT + C` | Control center |
| `CTRL + ALT + N` | Notifications (control center, notifications tab) |
| `SUPER + tab` | Window switcher |
| Media keys (`XF86Audio*`) | Volume up/down/mute, mic mute, play/pause, next, previous, stop, with Noctalia's OSD; also on the lockscreen |
| Brightness keys (`XF86MonBrightness*`, `XF86KbdBrightness*`, `laptop.lua`) | Screen and keyboard backlight up/down via Noctalia, with OSD |

All are `noctalia msg ...` calls in `keybinds.lua`.

**Config layering** (`nix/home/noctalia.nix:6-11`): built-ins, `/etc/xdg`, then `~/.config/noctalia/*.toml` (the Nix base, read-only), then `~/.local/state/noctalia/settings.toml` (GUI changes, **wins**). If an edit to `noctalia.nix` seems ignored, look for a stale key in the state file. The base mirrors the GUI state of 2026-12-13 (theme, widgets, default wallpaper), so a new host starts with the same look; later GUI edits (theme colors) stay local to the host in the state file. Per-monitor wallpaper paths are GUI state only. Noctalia's idle/lock is off: hypridle is the only idle manager. `swaynotificationcenter` is no longer installed, so it cannot take the notifications D-Bus name.

## Theming flow

1. Pick a wallpaper in the Noctalia picker (`CTRL+ALT+W` or `/wall`).
2. Noctalia's `hooks.wallpaper_changed` (`noctalia.nix:86`) records the path in `~/.cache/hypr/`, runs `wallust run <wallpaper> -s`.
3. wallust renders its templates (Hyprland Lua colors, kitty, rofi, ...).
4. The hook runs `hyprctl reload`, since Hyprland caches the colors until reload.
5. Modules read `$colorN` via `require("configs.colors")`.

Wallpapers live in `~/Pictures/wallpapers`; the legacy daemon is `awww` (formerly swww). `ALT+SHIFT+W` picks a random one via `wallpaper-random.sh`.

`scripts/system/refresh.sh` (`CTRL+ALT+R`) no longer restarts waybar/swaync/ags: it runs `noctalia msg config-reload`, relaunches `rainbow-borders.sh` and toggles hyprshade.

## Testing and live changes

Verify without touching the session: run the **store** `Hyprland` binary of the pinned nixpkgs (`nix build --no-link --print-out-paths .#nixosConfigurations.main.pkgs.hyprland`, non-`-man` output) with `HOME` set to a scratch directory containing the assembled `.config/hypr` (repo files plus the generated `monitors_local.lua`, `nix/plugins.lua`, `hypr-host.lua`):

```bash
HOME=<scratch> <store>/bin/Hyprland --verify-config -c <scratch>/.config/hypr/hyprland.lua
# -> config ok   |   settings.lua:52: unknown config key ...
```

Never use `-c` on the symlinked `~/.config/hypr` path: it resolves into the store and misses generated modules. Plugins are never loaded by the verifier, so `plugin.hy3.*` keys are unchecked.

Under Lua, **`hyprctl keyword` is rejected**. Use `hyprctl eval '<lua>'` (until next reload) or `hyprctl dispatch "hl.dsp..."`; reload with `hyprctl reload`. Scripts source `scripts/lib/hyprctl-compat.sh` (`hypr_provider`, `hypr_apply`, `hypr_set`, `hypr_dispatch_lua`, `hypr_getopt`), which picks eval or keyword from `hyprctl status -j` so they work under Lua (the hyprlang branch is legacy). `touchpad.sh`, `gamemode.sh`, `change-layout.sh`, `change-blur.sh`, `dpms.sh` and the hyprshade overlay use it. `hyprctl eval` reports Lua errors as text with exit code 0.

## Kept but not started

Kept but **not started** under Lua: waybar (`waybar/`, `scripts/theme/waybar-*.sh`), swaync (`swaync/`) and the rofi menus (`rofi/`, `wallpaper-select.sh`, `clip-manager.sh`), so switching back stays possible.

## Root-level configs

- `hypridle.conf` — idle management (dpms through `scripts/system/dpms.sh`)
- `hyprlock.conf` — kept, not used: the lock screen is Noctalia's (`CTRL+ALT+L` → `scripts/system/lock-screen.sh` → `noctalia msg session lock`; hypridle locks through `loginctl lock-session`, which Noctalia answers). hyprlock has no PAM service on these hosts.
- `pyprland.toml` — pyprland (scratchpads, magnify)

## Scripts

Lowercase kebab-case, grouped by function.

- `hardware/`: `brightness.sh`, `brightness-kbd.sh`, `media-ctrl.sh`, `touchpad.sh`, `volume.sh`
- `settings/`: `change-layout.sh`, `switch-keyboard-layout.sh`, `clip-manager.sh` (rofi, legacy), `refresh-no-waybar.sh` (legacy)
- `system/`: `airplane-mode.sh`, `autostart.sh`, `dpms.sh`, `kill-active-process.sh`, `lock-screen.sh`, `polkit.sh`, `polkit-nixos.sh`, `portal-hyprland.sh`, `refresh.sh`, `wlogout.sh`
- `theme/`: `change-blur.sh` (+ unreferenced `-2`, `-3`), `rainbow-borders.sh`, `wallpaper-{autochange,colors,effects,random,select,set}.sh`, `waybar-{cava,layout,styles}.sh` (waybar only)
- `utils/`: `gamemode.sh`, `htpc-remote.sh` (server), `music.sh`, `screenshot.sh`, `sounds.sh`, `uptime-nixos.sh`
- `lib/`: `hyprctl-compat.sh`

## Dependencies

noctalia, wallust, awww, hyprshade, cliphist, pyprland, hypridle, hyprlock, wl-clipboard. Only for the legacy path: waybar, swaync, rofi.

## Pending Cleanup

- [ ] Merge the three blur scripts (`change-blur.sh`, `-2`, `-3`) into one
- [ ] Remove unused waybar/swaync/rofi pieces if the USER decides (the `.conf` tree is already removed)
- [ ] Audit `laptop.lua` for relevance
