local wezterm = require 'wezterm'
local act = wezterm.action
local config = wezterm.config_builder()

--- Loads a module relative to the config directory, returning nil when the file
--- is absent. `require` is unusable here because it maps dots in a module name
--- to path separators.
local function require_optional(relative_path)
  local path = wezterm.config_dir .. '/' .. relative_path

  if #wezterm.glob(path) == 0 then
    return nil
  end

  return dofile(path)
end

-- Meta
config.automatically_reload_config = true
config.audible_bell = 'Disabled'

-- Rendering
config.freetype_load_flags = 'NO_HINTING'
config.freetype_load_target = "Light"
config.front_end = "WebGpu"
config.max_fps = 144
config.webgpu_preferred_adapter = {
  backend = 'Metal',
  device_type= "IntegratedGpu",
  name= "Apple M3 Pro",
}

-- Window
config.window_decorations = "RESIZE|MACOS_FORCE_DISABLE_SHADOW"
config.window_background_opacity = 0.975
config.macos_window_background_blur = 20

-- Layout
config.initial_rows = 50
config.initial_cols = 200

-- Tabs
config.use_fancy_tab_bar = false
config.enable_tab_bar = true
config.tab_bar_at_bottom = true
config.tab_max_width = 40
config.hide_tab_bar_if_only_one_tab = false
config.show_new_tab_button_in_tab_bar = false
config.inactive_pane_hsb = {
  saturation = 0.8,
  brightness = 0.8,
}

-- Fonts
config.harfbuzz_features = { 'zero', 'calt=1', 'clig=1', 'liga=1' }
config.font = wezterm.font('Hasklig', { weight = 'Medium' })
config.font_size = 14.5
config.line_height = 1.15
config.font_rules = {
  {
    italic = false,
    intensity = 'Half',
    font = wezterm.font('Hasklig', { weight = 'Regular' })
  },
  {
    italic = false,
    intensity = 'Normal',
    font = wezterm.font('Hasklig', { weight = 'Medium' })
  },
  {
    italic = false,
    intensity = 'Bold',
    font = wezterm.font('Hasklig', { weight = 'DemiBold' })
  },
  {
    italic = true,
    intensity = 'Normal',
    font = wezterm.font('Hasklig', { weight = 'Medium' })
   }
}

-- Cursor
config.cursor_blink_ease_in = 'Linear'
config.cursor_blink_ease_out = 'Linear'
config.cursor_blink_rate = 800

-- Colours
config.color_scheme_dirs = { '$HOME/.config/wezterm/colors' }
config.color_scheme = 'nerdyman'

-- Mouse bindings
config.mouse_bindings = {
  -- Change the default click behavior so that it only selects
  -- text and doesn't open hyperlinks
  {
    event = { Up = { streak = 1, button = 'Left' } },
    mods = 'NONE',
    action = act.CompleteSelection 'ClipboardAndPrimarySelection',
  },

  -- and make CTRL-Click open hyperlinks
  {
    event = { Up = { streak = 1, button = 'Left' } },
    mods = 'CTRL',
    action = act.OpenLinkAtMouseCursor,
  },
}

-- Key bindings
config.enable_kitty_keyboard = true
config.leader = { key = 'a', mods = 'CTRL' }
config.keys = {
  {
    key = 'H',
    mods = 'LEADER',
    action = act.AdjustPaneSize { 'Left', 5 },
  },
  {
    key = 'J',
    mods = 'LEADER',
    action = act.AdjustPaneSize { 'Down', 5 },
  },
  {
    key = 'K',
    mods = 'LEADER',
    action = act.AdjustPaneSize { 'Up', 5 }
  },
  {
    key = 'L',
    mods = 'LEADER',
    action = act.AdjustPaneSize { 'Right', 5 },
  },
  -- Make cmd arrow left go to start of the line
  {
    key = 'LeftArrow',
    mods = 'CMD',
    action = wezterm.action { SendString = "\x1bOH" },
  },
  -- Make cmd arrow right go to start of line
  {
    key = 'RightArrow',
    mods = 'CMD',
    action = wezterm.action { SendString = "\x1bOF" },
  },
   -- Make Option-Left equivalent to Alt-b which many line editors interpret as backward-word
  {
    key = "LeftArrow",
    mods = "OPT",
    action = act{ SendString = "\x1bb" }
  },
   -- Make Option-Right equivalent to Alt-f; forward-word
  {
    key = "RightArrow",
    mods = "OPT",
    action = act{ SendString = "\x1bf" }
  },
  -- Make cmd w close the current pane
  {
    key = 'w',
    mods = 'CMD',
    action = wezterm.action.CloseCurrentPane { confirm = true },
  },
  -- Make cmd shift w split the current pane horizontally and close the original pane
  {
    key = 'w',
    mods = 'CMD|SHIFT',
    action = wezterm.action_callback(function(window, pane)
      -- split off the current pane, creating a fresh sibling
      window:perform_action(act.SplitHorizontal { domain = 'CurrentPaneDomain' }, pane)
      -- close the ORIGINAL pane (targeted), so the new pane expands to fill it
      window:perform_action(act.CloseCurrentPane { confirm = false }, pane)
    end),
  },
  -- Set tab title
  {
    key = 'E',
    mods = 'CTRL|SHIFT',
    action = act.PromptInputLine {
      description = 'Set tab name:',
      action = wezterm.action_callback(function(window, pane, line)
        -- line will be `nil` if they hit escape without entering anything
        -- An empty string if they just hit enter
        -- Or the actual line of text they wrote
        if line then
          window:active_tab():set_title(line)
        end
      end),
    },
  },
  -- Open new pane
  {
    key = 'Enter',
    mods = 'SHIFT|CTRL',
    action = act.SplitVertical{ domain = 'CurrentPaneDomain' },
  },
  {
    key = 'Enter',
    mods = 'SHIFT',
    action = act.SplitHorizontal{ domain = 'CurrentPaneDomain' },
  },
	{
    key = 'F1',
    action = act.TogglePaneZoomState,
  },
  -- Cycle pane forward
  {
    key = '}',
    mods = 'SHIFT|CTRL',
    action = act{ActivatePaneDirection="Next"},
  },
  -- Cycle pane backwards
  {
    key = '{',
    mods = 'SHIFT|CTRL',
    action = act{ActivatePaneDirection="Prev"},
  },
  -- Cycle tab forward
  {
    key = 'RightArrow',
    mods = 'SHIFT|CTRL',
    action = act{ActivateTabRelative=1},
  },
  -- Cycle tab backwards
  {
    key = 'LeftArrow',
    mods = 'SHIFT|CTRL',
    action = act{ActivateTabRelative=-1},
  },
  -- Quit tab
  {
    key = 'Q',
    mods = 'SHIFT|CTRL',
    action = act{CloseCurrentTab={confirm=false}},
  },
  -- Show command menu
  {
    key = 'P',
    mods = 'SHIFT|CTRL',
    action = act.ActivateCommandPalette,
  },
}

-- Startup
local startup = require_optional 'scripts/startup.local.lua'

if startup then
  startup.setup()
end

return config

-- vim: set expandtab shiftwidth=2 softtabstop=2:
