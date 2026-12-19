local wezterm = require("wezterm")
local config = wezterm.config_builder()

config.font = wezterm.font("JetBrainsMono NF Medium")
config.font_size = 14.0

config.default_cursor_style = "BlinkingBar"
config.scrollback_lines = 10000

local appearance = wezterm.gui and wezterm.gui.get_appearance() or "Dark"

if appearance:find("Dark") then
    config.color_scheme = "GruvboxDarkHard"
    config.colors = {
        background = "#1d2021",
        foreground = "#ebdbb2",
    }
else
    config.color_scheme = "GruvboxLight"
    config.colors = {
        background = "#f9f5d7",
        foreground = "#3c3836",
    }
end

config.window_decorations = "RESIZE"
config.window_background_opacity = 1.0
config.enable_tab_bar = false

-- Works around a rendering bug after the Windows lock screen.
if wezterm.target_triple == "x86_64-pc-windows-msvc" then
    config.front_end = "OpenGL"
end

config.native_macos_fullscreen_mode = false

config.keys = {
    {
        key = "Enter",
        mods = "SHIFT",
        action = wezterm.action.SendString("\x1b[13;2u"),
    },
    {
        key = ";",
        mods = "CTRL",
        action = wezterm.action.SendString("\x1b[59;5u"),
    },
    {
        key = "Enter",
        mods = "ALT",
        action = wezterm.action.ToggleFullScreen,
    },
}

if wezterm.target_triple == "x86_64-pc-windows-msvc" then
    config.font_size = 10.0
    config.default_prog = { "wsl.exe", "-d", "NixOS", "--cd", "~" }
    -- \x17 is Ctrl+W: delete the previous word.
    table.insert(config.keys, {
        key = "Backspace",
        mods = "CTRL",
        action = wezterm.action.SendString("\x17"),
    })
elseif wezterm.target_triple == "aarch64-apple-darwin" or wezterm.target_triple == "x86_64-apple-darwin" then
    -- Option acts as Alt.
    config.send_composed_key_when_left_alt_is_pressed = false
    config.send_composed_key_when_right_alt_is_pressed = false
    -- \x15 is Ctrl+U: delete to the start of the line.
    table.insert(config.keys, {
        key = "Backspace",
        mods = "CMD",
        action = wezterm.action.SendString("\x15"),
    })
end

config.mouse_bindings = {
    {
        event = { Down = { streak = 1, button = "Right" } },
        mods = "NONE",
        action = wezterm.action.PasteFrom("Clipboard"),
    },
    {
        event = { Up = { streak = 1, button = "Left" } },
        mods = "NONE",
        action = wezterm.action.CompleteSelection("ClipboardAndPrimarySelection"),
    },
}

return config
