hl.workspace_rule({ workspace = "A", monitor = "DP-2", persistent = false, default_name = "Code" })
hl.workspace_rule({ workspace = "T", monitor = "DP-2", persistent = false, default_name = "Terminal" })
hl.workspace_rule({ workspace = "W", monitor = "DP-2", persistent = false, default_name = "Web" })
hl.workspace_rule({ workspace = "D", monitor = "DP-2", persistent = false, default_name = "Discord" })
hl.workspace_rule({ workspace = "M", monitor = "DP-2", persistent = false, default_name = "Music" })
hl.workspace_rule({ workspace = "Y", monitor = "DP-2", persistent = false, default_name = "YouTube" })

hl.config({
    binds = {
        hide_special_on_workspace_change = false
    }
})
