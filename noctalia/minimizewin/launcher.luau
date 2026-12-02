local helper = noctalia.expandPath("~/.local/bin/minimizewin")
local latestQuery = ""

local function matchesQuery(entry, query)
    if query == nil or query == "" then return true end
    local needle = string.lower(query)
    local haystack = string.lower(table.concat({
        tostring(entry.title or ""),
        tostring(entry.class or ""),
        tostring(entry.workspace_name or ""),
    }, " "))
    return string.find(haystack, needle, 1, true) ~= nil
end

local function shellQuote(value)
    return "'" .. string.gsub(value, "'", "'\\''") .. "'"
end
local function helperCommand(...)
    local parts = { shellQuote(helper) }
    for _, arg in ipairs({...}) do table.insert(parts, shellQuote(tostring(arg))) end
    return table.concat(parts, " ")
end

local function displayName(entry)
    local title = entry.title
    if title == nil or title == "" then title = entry.class or "Unknown window" end
    return title
end

function onQuery(query)
    latestQuery = query
    launcher.setResults(query, { { id = "__loading", title = "Searching minimized windows…", glyph = "loader" } })
    local started = noctalia.runAsync(helperCommand("list", "--json"), function(result)
        if latestQuery ~= query then return end
        if result.exitCode ~= 0 then
            launcher.setResults(query, { { id = "__error", title = "minimizewin helper unavailable", subtitle = result.stderr or "Install the helper first", glyph = "alert-circle" } })
            return
        end
        local ok, entries = pcall(noctalia.json.decode, result.stdout or "[]")
        if not ok or type(entries) ~= "table" then entries = {} end
        local results = {}
        for _, entry in ipairs(entries) do
            local address = tostring(entry.address or "")
            if address:match("^0x[%x]+$") and matchesQuery(entry, query) then
                table.insert(results, {
                    id = address,
                    title = displayName(entry),
                    subtitle = tostring(entry.class or "Application") .. " · workspace " .. tostring(entry.workspace_name or entry.workspace_id or "?"),
                    glyph = "app-window",
                })
            end
        end
        if #results == 0 then
            results = { { id = "__empty", title = "No minimized windows", subtitle = "Minimize a window with its titlebar button", glyph = "check-circle" } }
        end
        launcher.setResults(query, results)
    end)
    if not started then
        launcher.setResults(query, { { id = "__error", title = "Could not start minimizewin helper", glyph = "alert-circle" } })
    end
end

function onActivate(id)
    if not id:match("^0x[%x]+$") then return end
    noctalia.runAsync(helperCommand("restore", id), function(result)
        if result.exitCode ~= 0 then noctalia.notify("MinimizeWin", result.stderr or "Could not restore the selected window") end
    end)
end
