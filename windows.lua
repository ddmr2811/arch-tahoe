local root = os.getenv("HOME") .. "/.config/arch-tahoe/"
local file = io.open(root .. "mode", "r")
if not file then return end
local mode = file:read("*l")
file:close()
if mode ~= "MacLight" and mode ~= "MacDark" then return end
local theme = dofile(root .. "themes/" .. mode .. "/hyprland.lua")

hl.config({
    general = {
        gaps_in = 5,
        gaps_out = 10,
        border_size = theme.borderSize or 2,
        col = {
            active_border = theme.windowBorder or theme.activeBorder,
            inactive_border = theme.windowBorderInactive or theme.inactiveBorder,
        },
    },
    decoration = {
        rounding = theme.rounding or 10,
        -- Temas Mac: esquina continua tipo macOS. Sin la clave se queda la de Hyprland.
        rounding_power = theme.roundingPower,
        blur = {
            enabled = true,
            size = 6,
            passes = 2,
            new_optimizations = true,
            ignore_opacity = true,
            noise = 0.012,
            contrast = 0.9,
            brightness = 0.82,
            vibrancy = 0.15,
        },
        shadow = {
            enabled = true,
            range = theme.shadowRange or 28,
            render_power = theme.shadowPower or 3,
            offset = theme.shadowOffset or "0 6",
            color = theme.macWindows and theme.shadow or "rgba(00000070)",
            color_inactive = theme.macWindows and theme.shadowInactive or "rgba(00000038)",
        },
    },
})
hl.layer_rule({
    name = "blur-arch-tahoe",
    match = { namespace = "^arch-tahoe-(dock|bar|menu)$" },
    blur = true,
    ignore_alpha = 0.5,
})
hl.workspace_rule({ workspace = "f[1]", gaps_out = 0, gaps_in = 0, border_size = 0, no_rounding = true })

local MINIMIZE = [[hyprctl dispatch 'hl.dsp.window.move({ workspace = "special:minimized", follow = false })']]
-- Sin sombreadores se usa directamente el dispatcher, sin arrancar un cliente IPC.
local effects = io.open(root .. ".effects", "r")
if effects then
    effects:close()
    MINIMIZE = [[qs -p "$HOME/.config/arch-tahoe/shell" ipc call genie minimize >/dev/null 2>&1 || ]] .. MINIMIZE
end
local MAXIMIZE = [[hyprctl dispatch 'hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" })']]
local CLOSE = [[hyprctl dispatch 'hl.dsp.window.close()']]
if hl.plugin and hl.plugin.hyprbars then
    hl.config({
        plugin = {
            hyprbars = {
                enabled = true,
                bar_height = theme.titlebarHeight or 30,
                bar_color = theme.titlebar or "rgba(1d1d22f0)",
                bar_blur = true,
                ["col.text"] = theme.titlebarText or "rgba(e8e8ecff)",
                bar_text_font = theme.titlebarFont or "Hanken Grotesk",
                bar_text_size = theme.titlebarTextSize or 11,
                bar_text_weight = "medium",
                bar_text_align = "center",
                bar_buttons_alignment = "left",
                bar_padding = theme.titlebarPadding or 12,
                bar_button_padding = theme.buttonPadding or 8,
                bar_part_of_window = true,
                bar_precedence_over_border = true,
                icon_on_hover = true,
                inactive_button_color = theme.inactiveButton or "rgba(5a5a62ff)",
                on_double_click = MAXIMIZE,
            },
        },
    })
    hl.window_rule({
        name = "own-titlebar",
        match = { class = "^(vesktop|Slack|spotify|steam|code|Code|chromium|google-chrome)$" },
        ["hyprbars:no_bar"] = true,
    })

    -- Los temas Mac pueden dar a cada botón su propio color de símbolo.
    local icons = theme.buttonIcons or {}
    for i, button in ipairs({
        { bg_color = "rgb(ff5f57)", icon = "×", action = CLOSE },
        { bg_color = "rgb(febc2e)", icon = "−", action = MINIMIZE },
        { bg_color = "rgb(28c840)", icon = "+", action = MAXIMIZE },
    }) do
        button.fg_color = icons[i] or "rgb(3a1d1d)"
        button.size = theme.buttonSize or 13
        hl.plugin.hyprbars.add_button(button)
    end

    local function title(window)
        if not window.mapped then return end
        local class = window.initial_class or ""
        local name = class:match("([^.]+)$") or class
        if name ~= "" then hl.plugin.hyprbars.set_title(window, name) end
    end
    hl.on("window.open", title)
    for _, window in ipairs(hl.get_windows()) do title(window) end
end
