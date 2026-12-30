local configHome = os.getenv("XDG_CONFIG_HOME") or (os.getenv("HOME") .. "/.config")
local hyprlandBorderGap = 10;
local chromiumClassMatch = "^chrome-.*__-websidebar$";

function toggleWebSidebar(url)
    hl.window_rule({match = {class = chromiumClassMatch}, size = {"(monitor_w * 1/5)", "(monitor_h - "..(hyprlandBorderGap*2)..")"}})
    hl.window_rule({match = {class = chromiumClassMatch}, float = true})  
    hl.window_rule({match = {class = chromiumClassMatch}, move = {hyprlandBorderGap, hyprlandBorderGap}})
    hl.dispatch(hl.dsp.exec_cmd(  
        configHome .. "/hypr/scripts/web_sidebar.sh '" .. url .. "'"))  
end  

hl.curve("emphasizedDecel", {
    type = "bezier",
    points = {{0.05, 0.7}, {0.1, 1}}
})
hl.curve("emphasizedAccel", {
    type = "bezier",
    points = {{0.3, 0}, {0.8, 0.15}}
})
hl.animation({  
    leaf = "specialWorkspaceIn",  
    enabled = true,  
    speed = 2.8,  
    bezier = "emphasizedDecel",  
    style = "slide left"  
})  
hl.animation({  
    leaf = "specialWorkspaceOut",  
    enabled = true,  
    speed = 1.2,  
    bezier = "emphasizedAccel",  
    style = "slide right"  
})
