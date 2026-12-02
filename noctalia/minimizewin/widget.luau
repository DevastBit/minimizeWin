local helper = noctalia.expandPath("~/.local/bin/minimizewin")
local entries = {}
local busy = false

local function render()
    local children = {}
    local container = barWidget.isVertical() and ui.column or ui.row
    if #entries == 0 then
        table.insert(children, ui.label({ text = "No minimized windows" }))
    else
        for _, entry in ipairs(entries) do
            local address = tostring(entry.address or "")
            local title = tostring(entry.title or entry.class or "Window")
            local shortTitle = string.sub(title, 1, 20)
            if address ~= "" then
                table.insert(children, ui.button({
                    glyph = "app-window",
                    text = shortTitle,
                    tooltip = title .. " — click to restore",
                    variant = "ghost",
                    controlSize = "sm",
                    onClick = function() restoreAddress(address) end,
                }))
            end
        end
    end
    table.insert(children, ui.button({
        glyph = "refresh",
        tooltip = "Refresh minimized windows",
        variant = "ghost",
        controlSize = "sm",
        onClick = "refresh",
    }))
    barWidget.render(container({ gap = 4, align = "center" }, children))
end

function restoreAddress(address)
    noctalia.runAsync({ helper, "restore", address }, function(result)
        if result.exitCode ~= 0 then
            noctalia.notify("MinimizeWin", result.stderr or "Could not restore the selected window")
        end
        refresh()
    end)
end

function restoreLatest()
    noctalia.runAsync({ helper, "restore" }, function(result)
        if result.exitCode ~= 0 then
            noctalia.notify("MinimizeWin", result.stderr or "Could not restore the latest window")
        end
        refresh()
    end)
end

function refresh()
    if busy then return end
    busy = true
    local started = noctalia.runAsync({ helper, "list", "--json" }, function(result)
        busy = false
        if result.exitCode ~= 0 then
            entries = {}
            barWidget.render(ui.row({ gap = 4, align = "center" }, {
                ui.glyph({ name = "alert-circle", size = 14 }),
                ui.label({ text = "MinimizeWin helper unavailable" }),
                ui.button({ glyph = "refresh", tooltip = "Retry", variant = "ghost", onClick = "refresh" }),
            }))
            return
        end
        local ok, decoded = pcall(noctalia.json.decode, result.stdout or "[]")
        entries = ok and type(decoded) == "table" and decoded or {}
        render()
    end)
    if not started then busy = false end
end

function update()
    noctalia.setUpdateInterval(2500)
    refresh()
end

function onClick()
    refresh()
end
