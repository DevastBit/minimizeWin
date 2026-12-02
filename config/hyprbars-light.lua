local helper = (os.getenv("HOME") or "") .. "/.local/bin/minimizewin"
hl.config({
  plugin = { hyprbars = {
    enabled = true,
    bar_color = "rgb(f1f3f5)",
    col = { text = "rgb(202124)" },
    inactive_button_color = "rgb(dadce0)",
    bar_height = 30,
    bar_text_size = 12,
    bar_text_weight = "medium",
    bar_text_font = "Sans",
    bar_text_align = "left",
    bar_buttons_alignment = "right",
    bar_padding = 10,
    bar_button_padding = 7,
    bar_title_enabled = true,
    bar_part_of_window = true,
    bar_precedence_over_border = true,
    icon_on_hover = true,
    on_double_click = "hyprctl dispatch 'hl.dsp.window.fullscreen({ mode = \"maximized\", action = \"toggle\" })'",
  } },
})
-- Hyprbars places buttons right-to-left: close, maximize, minimize.
hl.plugin.hyprbars.add_button({bg_color="rgb(e05f5c)",fg_color="rgb(ffffff)",size=13,icon="×",action="hyprctl dispatch 'hl.dsp.window.close()'"})
hl.plugin.hyprbars.add_button({bg_color="rgb(e5b85c)",fg_color="rgb(202020)",size=13,icon="□",action="hyprctl dispatch 'hl.dsp.window.fullscreen({ mode = \"maximized\", action = \"toggle\" })'"})
hl.plugin.hyprbars.add_button({bg_color="rgb(62a8e5)",fg_color="rgb(ffffff)",size=13,icon="−",action=helper .. " minimize-active"})
