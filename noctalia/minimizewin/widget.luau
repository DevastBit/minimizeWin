local helper = noctalia.expandPath("~/.local/bin/minimizewin")
local entries = {}
local busy = false

local function shellQuote(value)
    return "'" .. string.gsub(value, "'", "'\\''") .. "'"
end

local function helperCommand(...)
    local parts = { shellQuote(helper) }
    for _, arg in ipairs({...}) do table.insert(parts, shellQuote(tostring(arg))) end
    return table.concat(parts, " ")
end

local function openSwitcher()
    -- togglePanel() requires plugin_api 25; this plugin intentionally targets
    -- API 13. Use the stable Noctalia IPC command supported by that API range.
    noctalia.runAsync("noctalia msg panel-open devastbit/minimizewin:switcher", function(result)
        if result.exitCode ~= 0 then
            noctalia.notify("MinimizeWin", result.stderr or "Could not open the switcher panel")
        end
    end)
end

local function render()
    barWidget.render(ui.button({
        glyph = "app-window",
        text = tostring(#entries),
        tooltip = "Minimized windows — click to browse thumbnails",
        variant = "ghost",
        onClick = openSwitcher,
    }))
end

function refresh()
    if busy then return end
    busy = true
    local started = noctalia.runAsync(helperCommand("list", "--json"), function(result)
        busy = false
        if result.exitCode ~= 0 then
            entries = {}
        else
            local ok, decoded = pcall(noctalia.json.decode, result.stdout or "[]")
            entries = ok and type(decoded) == "table" and decoded or {}
        end
        render()
    end)
    if not started then
        busy = false
        entries = {}
        render()
    end
end

function update()
    noctalia.setUpdateInterval(2500)
    refresh()
end

function onClick()
    openSwitcher()
end
