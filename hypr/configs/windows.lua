-- ============================================================
-- Window Rules - Lua port (hl.window_rule / hl.layer_rule), see windows.conf for the hyprlang original
-- See: https://wiki.hyprland.org/Configuring/Window-Rules/
-- To inspect window properties:
-- hyprctl clients | grep class
-- sleep 2; hyprctl layers | grep namespace
-- ============================================================

-- ---- OPACITY VARIABLES (unchanged) ----
local opacity9 = "0.9 0.9 0.9"
local opacity9_1 = "0.9 0.9 1"
local opacity9_8_9 = "0.9 0.8 0.9"
local opacity8 = "0.8 0.8 0.8"
local opacity8_1 = "0.8 0.8 1"
local opacity7 = "0.7 0.7 0.7"
local opacity7_1 = "0.7 0.7 1"

-- ============================================================
-- PRODUCTIVITY & COMMUNICATION
-- ============================================================

-- ----- WhatsApp -----
hl.window_rule({
    name = "whatsapp-opacity",
    match = {
        class = "[Ww]hats[Dd]esk",
    },
    opacity = opacity9,
})

-- ----- Anytype -----
hl.window_rule({
    name = "anytype-opacity",
    match = {
        class = "Anytype|anytype",
    },
    opacity = opacity9,
})

-- ----- ClickUp -----
hl.window_rule({
    name = "clickup-opacity",
    match = {
        class = "[Cc]lick[Uu]p",
    },
    opacity = opacity8,
})

-- ----- Obsidian -----
hl.window_rule({
    name = "obsidian-opacity",
    match = {
        class = "md.obsidian.Obsidian",
    },
    -- match:class = [Oo]bsidian
    opacity = opacity8,
})

-- ----- Electron -----
hl.window_rule({
    name = "electro-opacity",
    match = {
        class = "electron",
    },
    opacity = opacity8,
})

hl.window_rule({
    name = "hermes-web",
    match = {
        class = "hermes",
    },
    opacity = opacity8,
})

hl.window_rule({
    name = "vesktop",
    match = {
        class = "vesktop",
    },
    opacity = opacity7,
})

-- ============================================================
-- TERMINALS
-- ============================================================

hl.window_rule({
    name = "terminal-kitty-warp",
    match = {
        class = "kitty|warp-terminal",
    },
    opacity = opacity8,
})

hl.window_rule({
    name = "terminal-antigravity",
    match = {
        class = "[Aa]ntigravity",
    },
    opacity = opacity8,
})

hl.window_rule({
    name = "terminal-alacritty",
    match = {
        class = "Alacritty",
    },
    opacity = opacity8,
})

hl.window_rule({
    name = "cool-retro-terminal",
    match = {
        class = "cool-retro-term",
    },
    opacity = opacity8,
})

-- windowrule {
--   name = terminal-wezterm
--   match:class = org.wezfurlong.wezterm
--   opacity = $opacity8
-- }

-- ============================================================
-- CODE EDITORS & IDEs
-- ============================================================

-- ----- VSCode -----
local vscode = "VSCode|code-url-handler|[Vv]S[Cc]ode|code"

hl.window_rule({
    name = "vscode-opacity",
    match = {
        class = "^(" .. vscode .. ")$",
    },
    opacity = opacity8,
})

hl.window_rule({
    name = "vscode-workspace-float",
    match = {
        class = "codium|codium-url-handler|VSCodium",
        title = "Add Folder to Workspace",
    },
    float = true,
})

-- windowrule {
--   name = vscode-workspace
--   match:class = ^($vscode)$
--   workspace = 2
-- }

-- ----- Cursor -----
local cursor = "cursor|cursor-url-handler|[Cc]ursor"

hl.window_rule({
    name = "cursor-opacity",
    match = {
        class = "^(" .. cursor .. ")$",
    },
    opacity = opacity8,
})

-- ----- Windsurf -----
hl.window_rule({
    name = "windsurf-opacity",
    match = {
        class = "windsurf",
    },
    opacity = opacity8,
})

-- ----- JetBrains IDEs -----
local jetbrains = "jetbrains-.+"

hl.window_rule({
    name = "jetbrains-opacity",
    match = {
        class = "^(" .. jetbrains .. ")$",
    },
    opacity = opacity9,
})

-- windowrule {
--   name = jetbrains-workspace
--   match:class = ^($jetbrains)$
--   workspace = 2
-- }

-- ============================================================
-- DATABASE TOOLS
-- ============================================================

-- ----- DBeaver -----
hl.window_rule({
    name = "dbeaver-opacity",
    match = {
        class = "DBeaver",
    },
    opacity = opacity8_1,
})

-- ----- Beekeeper Studio -----
hl.window_rule({
    name = "beekeeper-opacity",
    match = {
        class = "beekeeper-studio",
    },
    opacity = opacity9,
})

-- ----- MongoDB Compass -----
hl.window_rule({
    name = "mongodb-compass-opacity",
    match = {
        class = "MongoDB Compass",
    },
    opacity = opacity8,
})

-- ----- Postman -----
hl.window_rule({
    name = "postman-opacity",
    match = {
        class = "[Pp]ostman",
    },
    opacity = opacity8,
})

-- ============================================================
-- WEB BROWSERS
-- ============================================================

-- ----- Zen Browser -----
hl.window_rule({
    name = "zen-browser-opacity",
    match = {
        class = "[Zz]en",
    },
    opacity = opacity8_1,
})

-- ----- Brave Browser -----
local browser = "[Bb]rave-browser(-beta|-dev|-nightly)?"
hl.window_rule({
    name = "brave-browser-opacity",
    match = {
        class = "^(" .. browser .. ")$",
    },
    opacity = opacity8,
})

-- ----- No Opacity Titles -----
hl.window_rule({
    name = "youtube",
    match = {
        title = ".*[Yy]ou[Tt]ube.*",
    },
    opacity = "1 1 1",
})

hl.window_rule({
    name = "twitch",
    match = {
        title = ".*[Tt]witch.*",
    },
    opacity = "1 1 1",
})

hl.window_rule({
    name = "maps",
    match = {
        title = ".*[Gg]oogle [Mm]aps.*",
    },
    opacity = "1 1 1",
})

hl.window_rule({
    name = "disney",
    match = {
        title = ".*[Dd]isney.*",
    },
    opacity = "1 1 1",
})

hl.window_rule({
    name = "netflix",
    match = {
        title = ".*[Nn]et[Ff]lix.*",
    },
    opacity = "1 1 1",
})

hl.window_rule({
    name = "hbo",
    match = {
        title = ".*HBO Max.*",
    },
    opacity = "1 1 1",
})

-- ============================================================
-- MEDIA & MUSIC
-- ============================================================

-- ----- Tidal -----
hl.window_rule({
    name = "tidal-opacity",
    match = {
        class = "tidal-hifi",
    },
    opacity = opacity9,
})

hl.window_rule({
    name = "ardour",
    match = {
        class = "Ardour",
    },
    opacity = opacity8,
})

-- ============================================================
-- EMAIL & MESSAGING
-- ============================================================

-- ----- Thunderbird -----
local thunderbird = "org.mozilla.Thunderbird"

hl.window_rule({
    name = "thunderbird-opacity",
    match = {
        class = "^(" .. thunderbird .. ")$",
    },
    opacity = opacity9_1,
})

-- ============================================================
-- FILE MANAGERS
-- ============================================================

-- ----- Thunar / Nautilus -----
local thunar = "[Tt]hunar|org.gnome.Nautilus"

hl.window_rule({
    name = "thunar-opacity",
    match = {
        class = "^(" .. thunar .. ")$",
    },
    opacity = opacity8,
})

hl.window_rule({
    name = "thunar-file-progress-center",
    match = {
        class = "[Tt]hunar",
        title = "File Operation Progress",
    },
    center = true,
    float = true,
})

hl.window_rule({
    name = "thunar-confirm-replace-center",
    match = {
        class = "[Tt]hunar",
        title = "Confirm to replace files",
    },
    center = true,
    float = true,
})

-- ============================================================
-- SYSTEM UTILITIES
-- ============================================================

-- ----- PulseAudio -----
hl.window_rule({
    name = "pulseaudio-opacity",
    match = {
        class = "org.pulseaudio.pavucontrol",
    },
    opacity = opacity7,
})

-- windowrule {
--   name = pulseaudio-center
--   match:class = org.pulseaudio.pavucontrol
--   center = on
-- }

-- ============================================================
-- EDUCATIONAL & MATH
-- ============================================================

-- ----- GeoGebra -----
hl.window_rule({
    name = "geogebra-opacity",
    match = {
        class = "GeoGebra",
    },
    opacity = opacity8_1,
})

-- ============================================================
-- CHAT & SOCIAL
-- ============================================================

-- ----- Flare -----
hl.window_rule({
    name = "flare-opacity",
    match = {
        class = "Flare",
    },
    opacity = opacity8_1,
})

-- ============================================================
-- GLOBAL WINDOW BEHAVIORS
-- ============================================================

-- ----- Picture-in-Picture -----
hl.window_rule({
    name = "pip-config",
    match = {
        title = "^(Picture-in-Picture)$",
    },
    -- move = 72% 7%
    -- size = 25% 25%
    -- pin = on
    float = false,
    opacity = "1 1",
})

-- ----- Idle Inhibit (Fullscreen Apps) -----
hl.window_rule({
    name = "idle-inhibit-fullscreen-class",
    match = {
        class = "^(*)$",
    },
    idle_inhibit = "fullscreen",
})

hl.window_rule({
    name = "idle-inhibit-fullscreen-title",
    match = {
        title = "^(*)$",
    },
    idle_inhibit = "fullscreen",
})

hl.window_rule({
    name = "idle-inhibit-fullscreen-state",
    match = {
        fullscreen = true,
    },
    idle_inhibit = "fullscreen",
})

-- ============================================================
-- FLOATING WINDOW RULES
-- ============================================================

hl.window_rule({
    name = "float-polkit",
    match = {
        class = "org.kde.polkit-kde-authentication-agent-1",
    },
    float = true,
})

hl.window_rule({
    name = "float-zoom-onedriver",
    match = {
        class = "[Zz]oom|onedriver|onedriver-launcher",
    },
    float = true,
})

hl.window_rule({
    name = "float-xdg-portal",
    match = {
        class = "xdg-desktop-portal-gtk",
    },
    float = true,
})

hl.window_rule({
    name = "float-calculator",
    match = {
        class = "org.gnome.Calculator",
        title = "Calculator",
    },
    float = true,
})

hl.window_rule({
    name = "float-rofi",
    match = {
        class = "^([Rr]ofi)$",
    },
    float = true,
    opacity = "0.9 0.6",
})

hl.window_rule({
    name = "float-image-viewer",
    match = {
        class = "^(eog|org.gnome.Loupe)$",
    },
    float = true,
})

hl.window_rule({
    name = "float-theme-tools",
    match = {
        class = "^(nwg-look|qt5ct|qt6ct)$",
    },
    float = true,
    opacity = "0.9 0.8",
})

hl.window_rule({
    name = "float-video-players",
    match = {
        class = "^(mpv|com.github.rafostar.Clapper)$",
    },
    float = true,
})

hl.window_rule({
    name = "float-network-tools",
    match = {
        class = "^(nm-applet|nm-connection-editor|blueman-manager)$",
    },
    float = true,
})

hl.window_rule({
    name = "float-system-monitor",
    match = {
        class = "^(gnome-system-monitor|org.gnome.SystemMonitor)$",
    },
    float = true,
    size = "70% 70%",
    opacity = "0.82 0.75",
})

hl.window_rule({
    name = "float-yad-icon-browser",
    match = {
        class = "^(yad)$",
    },
    float = true,
    opacity = "0.9 0.8",
})

hl.window_rule({
    name = "float-wifi-hotspot",
    match = {
        class = "^(wihotspot(-gui)?)$",
    },
    float = true,
    size = "70% 70%",
})

hl.window_rule({
    name = "float-document-viewer",
    match = {
        class = "^(evince)$",
    },
    float = true,
    size = "70% 70%",
    opacity = "0.94 0.86",
})

hl.window_rule({
    name = "float-archive-manager",
    match = {
        class = "^(file-roller|org.gnome.FileRoller)$",
    },
    float = true,
    size = "60% 70%",
    opacity = "0.9 0.8",
})

hl.window_rule({
    name = "float-disk-usage",
    match = {
        class = "^([Bb]aobab|org.gnome.[Bb]aobab)$",
    },
    float = true,
    opacity = "0.94 0.86",
})

hl.window_rule({
    name = "float-kvantum-manager",
    match = {
        title = "Kvantum Manager",
    },
    float = true,
    size = "60% 70%",
    opacity = "0.9 0.8",
})

hl.window_rule({
    name = "float-steam-dialogs",
    match = {
        class = "^([Ss]team)$",
        title = "^((?![Ss]team).*|[Ss]team [Ss]ettings)$",
    },
    float = true,
})

hl.window_rule({
    name = "float-qalculate",
    match = {
        class = "^([Qq]alculate-gtk)$",
    },
    float = true,
})

-- windowrule {
--   name = float-whatsapp
--   match:class = ^([Ww]hatsdesk)$
--   float = on
--   size = 60% 70%
-- }

hl.window_rule({
    name = "float-ferdium",
    match = {
        class = "^([Ff]erdium)$",
    },
    float = true,
    size = "60% 70%",
    opacity = "0.9 0.7",
})

-- ============================================================
-- ADDITIONAL OPACITY RULES (fallback / catch-all)
-- ============================================================

hl.window_rule({
    name = "opacity-firefox",
    match = {
        class = "^([Ff]irefox|org.mozilla.firefox|[Ff]irefox-esr)$",
    },
    opacity = "0.9 0.7",
})

hl.window_rule({
    name = "opacity-thorium",
    match = {
        class = "^([Tt]horium-browser)$",
    },
    opacity = "0.9 0.6",
})

hl.window_rule({
    name = "opacity-edge",
    match = {
        class = "^([Mm]icrosoft-edge(-stable|-beta|-dev|-unstable)?)$",
    },
    opacity = "0.9 0.8",
})

hl.window_rule({
    name = "opacity-chrome",
    match = {
        class = "^(google-chrome(-beta|-dev|-unstable)?)$",
    },
    opacity = "0.9 0.8",
})

hl.window_rule({
    name = "opacity-chrome-pwa",
    match = {
        class = "^(chrome-.+-Default)$",
    },
    -- opacity = 0.94 0.86
})

hl.window_rule({
    name = "opacity-pcmanfm",
    match = {
        class = "^(pcmanfm-qt)$",
    },
    opacity = "0.8 0.6",
})

hl.window_rule({
    name = "opacity-text-editors",
    match = {
        class = "^(gedit|org.gnome.TextEditor|mousepad)$",
    },
    opacity = "0.8 0.7",
})

hl.window_rule({
    name = "opacity-deluge",
    match = {
        class = "^(deluge)$",
    },
    opacity = "0.9 0.8",
})

hl.window_rule({
    name = "opacity-vscodium",
    match = {
        class = "^(VSCodium|codium-url-handler)$",
    },
    opacity = "0.9 0.7",
})

hl.window_rule({
    name = "opacity-obs",
    match = {
        class = "^(com.obsproject.Studio)$",
    },
    opacity = "0.9 0.7",
})

hl.window_rule({
    name = "opacity-audacious",
    match = {
        class = "^([Aa]udacious)$",
    },
    opacity = "0.9 0.7",
})

hl.window_rule({
    name = "opacity-discord-vesktop",
    match = {
        class = "^([Dd]iscord|[Vv]esktop)$",
    },
    opacity = "0.94 0.86",
})

hl.window_rule({
    name = "opacity-telegram",
    match = {
        class = "^(org.telegram.desktop|io.github.tdesktop_x64.TDesktop)$",
    },
    opacity = "0.9 0.8",
})

hl.window_rule({
    name = "opacity-element-matrix",
    match = {
        class = "^(im.riot.Riot)$",
    },
    opacity = "0.9 0.8",
})

hl.window_rule({
    name = "opacity-warp-file-transfer",
    match = {
        class = "^(app.drey.Warp)$",
    },
    opacity = "0.8 0.7",
})

hl.window_rule({
    name = "opacity-seahorse",
    match = {
        class = "^(seahorse)$",
    },
    opacity = "0.9 0.8",
})

hl.window_rule({
    name = "opacity-xdg-portal-gtk",
    match = {
        class = "^(xdg-desktop-portal-gtk)$",
    },
    opacity = "0.9 0.8",
    size = "70% 70%",
})

hl.window_rule({
    name = "opacity-qt6ct",
    match = {
        class = "^(qt6ct)$",
    },
    size = "60% 70%",
})

-- ============================================================
-- WORKSPACE RULES (commented examples)
-- ============================================================

-- windowrule {
--   name = workspace-browsers
--   match:class = ^([Ff]irefox|org.mozilla.firefox|[Ff]irefox-esr)$
--   workspace = 2
-- }

-- windowrule {
--   name = workspace-edge
--   match:class = ^([Mm]icrosoft-edge(-stable|-beta|-dev|-unstable)?)$
--   workspace = 2
-- }

-- windowrule {
--   name = workspace-chrome
--   match:class = ^([Gg]oogle-chrome(-beta|-dev|-unstable)?)$
--   workspace = 2
-- }

-- windowrule {
--   name = workspace-thunar
--   match:class = ^([Tt]hunar)$
--   workspace = 3
-- }

-- windowrule {
--   name = workspace-obs
--   match:class = ^(com.obsproject.Studio)$
--   workspace = 4
-- }

-- windowrule {
--   name = workspace-steam
--   match:class = ^([Ss]team)$
--   workspace = 5
-- }

-- windowrule {
--   name = workspace-lutris
--   match:class = ^([Ll]utris)$
--   workspace = 5
-- }

-- windowrule {
--   name = workspace-discord
--   match:class = ^([Dd]iscord|[Ww]ebCord|[Vv]esktop)$
--   workspace = 7
-- }

-- windowrule {
--   name = workspace-ferdium
--   match:class = ^([Ff]erdium)$
--   workspace = 7
-- }

-- windowrule {
--   name = workspace-whatsdesk
--   match:class = ^([Ww]hatsdesk)$
--   workspace = 7
-- }

-- windowrule {
--   name = workspace-virt-manager-silent
--   match:class = ^(virt-manager)$
--   workspace = 6 silent
-- }

-- windowrule {
--   name = workspace-audacious-silent
--   match:class = ^([Aa]udacious)$
--   workspace = 9 silent
-- }

-- ============================================================
-- LEGACY / COMMENTED RULES
-- ============================================================

-- windowrule {
--   name = gamescope-noblur
--   match:class = gamescope
--   no_blur = on
-- }

-- windowrule {
--   name = gamescope-fullscreen
--   match:class = ^(gamescope)$
--   fullscreen = on
--   workspace = 6 silent
-- }

-- ============================================================
-- LAYER RULES (unchanged)
-- ============================================================

-- layerrule = blur on, match:namespace rofi
-- layerrule = opacity $opacity8, match:namespace rofi
-- layerrule = ignorezero, <rofi>
-- layerrule = ignorezero, overview
-- layerrule = blur, overview

hl.layer_rule({ match = { namespace = "waybar" }, blur = true })
hl.layer_rule({ match = { namespace = "waybar" }, ignore_alpha = 0.5 })

hl.layer_rule({ match = { namespace = "rofi" }, blur = true })
-- hl.layer_rule({ match = { namespace = "rofi" }, ignore_alpha = 0.5 })
hl.layer_rule({ match = { namespace = "rofi" }, animation = "popin 90%" })

hl.layer_rule({ match = { namespace = "swaync-control-center" }, blur = true })
hl.layer_rule({ match = { namespace = "swaync-control-center" }, ignore_alpha = 0.5 })

hl.layer_rule({ match = { namespace = "swaync-notification-window" }, blur = true })
hl.layer_rule({ match = { namespace = "swaync-notification-window" }, ignore_alpha = 0.5 })

-- slurp: no fade/slide-out, otherwise grim captures the overlay mid-animation
hl.layer_rule({ match = { namespace = "selection" }, no_anim = true })
