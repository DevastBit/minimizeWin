local helper = noctalia.expandPath("~/.local/bin/minimizewin")
local count = 0
local busy = false
local function refresh()
    if busy then return end
    busy = true
    local started = noctalia.runAsync({ helper, "list", "--json" }, function(result)
        busy = false
        if result.exitCode ~= 0 then
            barWidget.setGlyph("alert-circle")
            barWidget.setText("MinimizeWin")
            barWidget.setTooltip(result.stderr or "minimizewin helper unavailable")
            return
        end
        local ok, entries = pcall(noctalia.json.decode, result.stdout or "[]")
        if not ok or type(entries) ~= "table" then entries = {} end
        count = #entries
        barWidget.setGlyph("app-window")
        barWidget.setText("Minimized " .. tostring(count))
        barWidget.setTooltip(tostring(count) .. " minimized windows — click to restore latest")
    end)
    if not started then busy = false end
end
function update()
    noctalia.setUpdateInterval(2500)
    refresh()
end
function onClick()
    if count == 0 then refresh(); return end
    noctalia.runAsync({ helper, "restore" }, function(result)
        if result.exitCode ~= 0 then noctalia.notify("MinimizeWin", result.stderr or "Could not restore the window") end
        refresh()
    end)
end
