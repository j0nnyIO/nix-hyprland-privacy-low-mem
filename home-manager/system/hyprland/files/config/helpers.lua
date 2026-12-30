local function shell_quote(value)
    return "'" .. tostring(value):gsub("'", "'\\''") .. "'"
end

local function add_params(command, params)
    for _, param in ipairs(params or {}) do
        command = command .. " " .. shell_quote(param)
    end
    return command
end


function bind_app_workspace(key, workspace, app_class, command)
    hl.bind(key, function()

        local is_open = false
        for _, win in ipairs(hl.get_windows()) do
            if (win.class or ""):lower() == app_class:lower() then
                is_open = true
                break
            end
        end

        if not is_open then
            hl.dispatch(hl.dsp.exec_cmd(command))
        end
    end)
end

function toggle_process(programname, params)
    local quoted_name = shell_quote(programname)
    local check = io.popen(
        "pidof " .. quoted_name .. " >/dev/null 2>&1 && echo running"
    )
    local running = check and check:read("*l") == "running"
    if check then check:close() end

    if running then
        os.execute("pkill " .. quoted_name .. " >/dev/null 2>&1")
        return
    end

    local command = add_params(shell_quote(programname), params)
    hl.dispatch(hl.dsp.exec_cmd(command))
end

function toggle_terminal_program(terminal_name, title_name, programname, params)
    for _, win in ipairs(hl.get_windows()) do
        if win.title == title_name then
            hl.dispatch(hl.dsp.window.close({ window = win }))
            return
        end
    end

    local command = table.concat({
        shell_quote(terminal_name),
        shell_quote("--title=" .. title_name),
        "-e",
        shell_quote(programname)
    }, " ")

    command = add_params(command, params)
    hl.dispatch(hl.dsp.exec_cmd(command))
end

function start_waybar_if_not_running()
    local check = io.popen("pidof waybar 2>/dev/null")
    local running = check and check:read("*l")
    if check then check:close() end
    if running then return end

    os.execute("waybar --bar main-bar --log-level error >/dev/null 2>&1 &")
end
