-- minimizeWin titlebar controls
-- Load this after Hyprland's Lua API (hl) and the official hyprbars plugin
-- have been initialized.

hl.config({
    plugin = {
        hyprbars = {
            enabled = true,
            bar_height = 28,
            bar_text_size = 11,
            bar_text_font = "Sans",
            bar_text_align = "left",
            bar_buttons_alignment = "right",
            bar_padding = 9,
            bar_button_padding = 7,
            bar_title_enabled = true,
            on_double_click = [[hyprctl eval 'hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" })']],
        },
    },
})

-- Hyprbars places buttons from right to left in the order they are added.
-- Close (rightmost)
hl.plugin.hyprbars.add_button({
    bg_color = "rgb(e05f5c)",
    fg_color = "rgb(ffffff)",
    size = 12,
    icon = "×",
    action = "hyprctl dispatch killactive",
})

-- Maximize / restore (middle)
hl.plugin.hyprbars.add_button({
    bg_color = "rgb(e5b85c)",
    fg_color = "rgb(202020)",
    size = 12,
    icon = "□",
    action = [[hyprctl eval 'hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" })']],
})

-- Minimize (leftmost)
hl.plugin.hyprbars.add_button({
    bg_color = "rgb(62a8e5)",
    fg_color = "rgb(ffffff)",
    size = 12,
    icon = "−",
    action = [["$HOME/.local/bin/minimizewin" minimize-active]],
})
