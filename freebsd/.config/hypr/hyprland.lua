local programs = require("hyprland-program")

require("hyprland-keybind")
require("hyprland-layout")
require("hyprland-theme")
require("hyprland-window")

-- -------------------------------------------------------------------------- --
--                                Environment                                 --
-- -------------------------------------------------------------------------- --

hl.env("HYPRCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_THEME", "Catppucin-Mocha-Sky")
hl.env(
    "SSH_AUTH_SOCK",
    (os.getenv("XDG_RUNTIME_DIR") or ("/var/run/xdg/" .. os.getenv("USER"))) .. "/keyring/ssh",
    true
)

-- -------------------------------------------------------------------------- --
--                                  Monitors                                  --
-- -------------------------------------------------------------------------- --

hl.monitor({
    output = "",
    mode = "preferred",
    position = "auto",
    scale = "auto",
})

-- -------------------------------------------------------------------------- --
--                                 Auto start                                 --
-- -------------------------------------------------------------------------- --

hl.on("hyprland.start", function()
    hl.exec_cmd(
        "dbus-update-activation-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP HYPRLAND_INSTANCE_SIGNATURE"
    )
    hl.exec_cmd("gnome-keyring-daemon --start --components=secrets,ssh")
    hl.exec_cmd("/usr/local/libexec/hyprpolkitagent")

    hl.exec_cmd("hypridle")
    hl.exec_cmd("hyprpaper")
    hl.exec_cmd("nm-applet")
    hl.exec_cmd("qs")

    hl.exec_cmd(programs.terminal)
end)
