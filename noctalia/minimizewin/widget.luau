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

local restoreAddress
local function render()
    local children = {}
    local container = barWidget.isVertical() and ui.column or ui.row
    if #entries == 0 then
        table.insert(children, ui.label({ text = "No minimized windows" }))
    else
        for _, entry in ipairs(entries) do
            local address = tostring(entry.address or "")
            local title = tostring(entry.title or entry.class or "Window")
            if address:match("^0x[%x]+$") then
                table.insert(children, ui.button({
                    key = address,
                    glyph = "app-window",
                    text = title,
                    tooltip = title .. " — click to restore",
                    variant = "ghost",
                    onClick = function() restoreAddress(address) end,
                }))
            end
        end
    end
    table.insert(children, ui.button({
        glyph = "refresh",
        tooltip = "Refresh minimized windows",
        variant = "ghost",
        onClick = function() refresh() end,
    }))
    barWidget.render(container({ gap = 4, align = "center" }, children))
end

restoreAddress = function(address)
    noctalia.runAsync(helperCommand("restore", address), function(result)
        if result.exitCode ~= 0 then
            noctalia.notify("MinimizeWin", result.stderr or "Could not restore the selected window")
        end
        refresh()
    end)
end

function refresh()
    if busy then return end
    busy = true
    local started = noctalia.runAsync(helperCommand("list", "--json"), function(result)
        busy = false
        if result.exitCode ~= 0 then
            entries = {}
            local container = barWidget.isVertical() and ui.column or ui.row
            barWidget.render(container({ gap = 4, align = "center" }, {
                ui.glyph({ name = "alert-circle", size = 14 }),
                ui.label({ text = "MinimizeWin helper unavailable" }),
                ui.button({ glyph = "refresh", tooltip = "Retry", variant = "ghost", onClick = function() refresh() end }),
            }))
            return
        end
        local ok, decoded = pcall(noctalia.json.decode, result.stdout or "[]")
        entries = ok and type(decoded) == "table" and decoded or {}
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
    refresh()
end
