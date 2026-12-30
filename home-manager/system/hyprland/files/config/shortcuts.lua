local mainMod = "SUPER"
local ipc = "noctalia msg "


hl.bind("XF86AudioNext", hl.dsp.exec_cmd("mpc next"))
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("mpc prev"))
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("mpc toggle"))
hl.bind("XF86AudioStop", hl.dsp.exec_cmd("mpc stop"))

hl.bind(mainMod .. "+E", hl.dsp.exec_cmd("nemo"))
hl.bind(mainMod .. "+P", function() toggle_process("hyprpicker --autocopy", {}) end)

hl.bind(mainMod .. "+ALT+C", function() toggleWebSidebar("https://duck.ai") end)


hl.bind(mainMod .. "+V", hl.dsp.exec_cmd(ipc .. "panel-toggle clipboard"))
hl.bind(mainMod .. "+N", hl.dsp.exec_cmd(ipc .. "panel-toggle noctalia/notes:panel"))
hl.bind("CTRL+SHIFT+3", hl.dsp.exec_cmd(ipc .. "screenshot-window"))
hl.bind("CTRL+SHIFT+4", hl.dsp.exec_cmd(ipc .. "screenshot-region"))
hl.bind("CTRL+SHIFT+5", hl.dsp.exec_cmd(ipc .. "screenshot-fullscreen"))
hl.bind("CTRL+SHIFT+6", hl.dsp.exec_cmd(ipc .. "plugin noctalia/screen_recorder:service all start"))
hl.bind("CTRL+SHIFT+7", hl.dsp.exec_cmd(ipc .. "plugin noctalia/screen_recorder:service all stop"))
hl.bind("CTRL+ALT+L", hl.dsp.exec_cmd(ipc .. "session lock"))


hl.bind(mainMod .. "+R", hl.dsp.exec_cmd(ipc .. "panel-toggle launcher"))
hl.bind(mainMod .. "+S", hl.dsp.exec_cmd(ipc .. "panel-toggle control-center"))
hl.bind(mainMod .. "+comma", hl.dsp.exec_cmd(ipc .. "settings-toggle"))
hl.bind("ALT + Tab", hl.dsp.exec_cmd(ipc .. "window-switcher hold"))
hl.bind("ALT + SHIFT + Tab", hl.dsp.exec_cmd(ipc .. "window-switcher hold reverse"))

hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd(ipc .. "volume-up"))
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd(ipc .. "volume-down"))
hl.bind("XF86AudioMute", hl.dsp.exec_cmd(ipc .. "volume-mute"))
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd(ipc .. "brightness-up"))
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd(ipc .. "brightness-down"))

hl.window_rule({
    match = { class = "dev.noctalia.Noctalia" },
    float = true,
    size = "monitor_w*0.5625 monitor_h*0.85",
})

hl.layer_rule({
    name = "noctalia-no-anim",
    match = {
        namespace = "^noctalia-(bar-.+|notification|dock|panel|attached-panel|osd|window-switcher)$",
    },
    no_anim = true,
})

hl.layer_rule({
    name = "noctalia-blur",
    match = {
        namespace = "^noctalia-(bar-.+|notification|dock|panel|attached-panel|osd|window-switcher)$",
    },
    ignore_alpha = 0.5,
    blur = true,
    blur_popups = true,
})
