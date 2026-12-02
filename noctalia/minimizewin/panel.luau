local helper = noctalia.expandPath("~/.local/bin/minimizewin")
local entries = {}
local selected = 1
local busy = false
local columns = 3

local function shellQuote(value)
    return "'" .. string.gsub(value, "'", "'\\''") .. "'"
end

local function helperCommand(...)
    local parts = { shellQuote(helper) }
    for _, arg in ipairs({...}) do table.insert(parts, shellQuote(tostring(arg))) end
    return table.concat(parts, " ")
end

local render
local function selectedAddress()
    local entry = entries[selected]
    return entry and tostring(entry.address or "") or ""
end

local function restore(address)
    if address == nil or not address:match("^0x[%x]+$") then return end
    noctalia.runAsync(helperCommand("restore", address), function(result)
        if result.exitCode ~= 0 then
            noctalia.notify("MinimizeWin", result.stderr or "Could not restore the selected window")
        end
        refresh()
    end)
end

local function restoreAll()
    if #entries == 0 then return end
    noctalia.runAsync(helperCommand("restore-all"), function(result)
        if result.exitCode ~= 0 then
            noctalia.notify("MinimizeWin", result.stderr or "Some windows could not be restored")
            refresh()
        else
            panel.close()
        end
    end)
end

render = function()
    local rows = {}
    local row = {}
    for index, entry in ipairs(entries) do
        local address = tostring(entry.address or "")
        local title = tostring(entry.title or entry.class or "Window")
        local app = tostring(entry.class or "Application")
        if address:match("^0x[%x]+$") then
            local cardAddress = address
            local cardIndex = index
            local children = {}
            local thumbnail = tostring(entry.thumbnail or "")
            if thumbnail ~= "" then
                table.insert(children, ui.image({
                    path = thumbnail,
                    width = 260,
                    height = 148,
                    fit = "contain",
                    radius = 8,
                }))
            else
                table.insert(children, ui.column({
                    width = 260,
                    height = 148,
                    fill = "surface",
                    radius = 8,
                    align = "center",
                    justify = "center",
                }, {
                    ui.glyph({ name = "app-window", size = 46, color = "on_surface_variant" }),
                }))
            end
            table.insert(children, ui.label({
                text = title,
                fontSize = 13,
                fontWeight = "bold",
                maxWidth = 260,
                maxLines = 1,
            }))
            table.insert(children, ui.label({
                text = app .. " · " .. tostring(entry.workspace_name or ("Workspace " .. tostring(entry.workspace_id or "?"))),
                fontSize = 11,
                color = "on_surface_variant",
                maxWidth = 260,
                maxLines = 1,
            }))
            table.insert(row, ui.column({
                key = cardAddress,
                width = 276,
                padding = 8,
                gap = 6,
                fill = index == selected and "surface_variant" or "surface",
                border = index == selected and "primary" or "outline",
                borderWidth = index == selected and 2 or 1,
                radius = 12,
                onClick = function() restore(cardAddress) end,
                onHover = function(state)
                    if state == "true" and selected ~= cardIndex then
                        selected = cardIndex
                        render()
                    end
                end,
            }, children))
            if #row == columns then
                table.insert(rows, ui.row({ gap = 12, align = "start" }, row))
                row = {}
            end
        end
    end
    if #row > 0 then table.insert(rows, ui.row({ gap = 12, align = "start" }, row)) end

    local content
    if #entries == 0 then
        content = ui.column({
            flexGrow = 1,
            align = "center",
            justify = "center",
            gap = 10,
            padding = 24,
        }, {
            ui.glyph({ name = "app-window", size = 48, color = "on_surface_variant" }),
            ui.label({ text = "No minimized windows", fontSize = 16, fontWeight = "bold" }),
            ui.label({ text = "Windows you minimize will appear here.", color = "on_surface_variant" }),
        })
    else
        content = ui.scroll({ flexGrow = 1, gap = 12 }, rows)
    end

    panel.render(ui.column({ gap = 12, padding = 16, flexGrow = 1 }, {
        ui.row({ align = "center", justify = "space_between" }, {
            ui.column({ gap = 2 }, {
                ui.label({ text = "Minimized Windows", fontSize = 18, fontWeight = "bold" }),
                ui.label({ text = tostring(#entries) .. " hidden window(s) · " .. tostring(selected) .. " selected", color = "on_surface_variant", fontSize = 11 }),
            }),
            ui.button({ glyph = "refresh", tooltip = "Refresh (Ctrl+R)", variant = "ghost", onClick = function() refresh() end }),
        }),
        content,
        ui.separator({}),
        ui.row({ align = "center", justify = "space_between" }, {
            ui.label({ text = "← → ↑ ↓ Navigate   Enter Restore   A Restore All   Esc Close", color = "on_surface_variant", fontSize = 11 }),
            ui.row({ gap = 8 }, {
                ui.button({ text = "Restore selected", glyph = "corner-up-left", variant = "primary", enabled = #entries > 0, onClick = function() restore(selectedAddress()) end }),
                ui.button({ text = "Restore all", glyph = "layers", variant = "secondary", enabled = #entries > 0, onClick = restoreAll }),
                ui.button({ glyph = "x", tooltip = "Close (Esc)", variant = "ghost", onClick = function() panel.close() end }),
            }),
        }),
    }))
end

function refresh()
    if busy then return end
    busy = true
    local started = noctalia.runAsync(helperCommand("list", "--json"), function(result)
        busy = false
        if result.exitCode ~= 0 then
            entries = {}
            noctalia.notify("MinimizeWin", result.stderr or "Could not read minimized windows")
            render()
            return
        end
        local ok, decoded = pcall(noctalia.json.decode, result.stdout or "[]")
        entries = ok and type(decoded) == "table" and decoded or {}
        if selected > #entries then selected = #entries end
        if selected < 1 and #entries > 0 then selected = 1 end
        render()
    end)
    if not started then
        busy = false
        entries = {}
        render()
    end
end

function onOpen()
    selected = 1
    refresh()
end

function onKey(chord, pressed)
    if not pressed then return end
    if chord == "left" then
        selected = math.max(1, selected - 1)
        render()
    elseif chord == "right" then
        selected = math.min(#entries, selected + 1)
        render()
    elseif chord == "up" then
        selected = math.max(1, selected - columns)
        render()
    elseif chord == "down" then
        selected = math.min(#entries, selected + columns)
        render()
    elseif chord == "Return" or chord == "r" then
        restore(selectedAddress())
    elseif chord == "a" or chord == "ctrl+Return" then
        restoreAll()
    elseif chord == "ctrl+r" then
        refresh()
    end
end
