local wezterm = require 'wezterm'
local act = wezterm.action
local config = wezterm.config_builder()

-- ── Look ────────────────────────────────────────────────
config.color_scheme = 'Catppuccin Mocha'
config.font = wezterm.font_with_fallback {
  { family = 'JetBrains Mono', weight = 'Medium' },
  'Symbols Nerd Font Mono',
}
config.font_size = 14.0
config.line_height = 1.1

-- Transparency + frosted-glass blur (macOS)
config.window_background_opacity = 0.82
config.macos_window_background_blur = 30
config.text_background_opacity = 1.0

-- Window chrome
config.window_decorations = 'RESIZE|INTEGRATED_BUTTONS'
config.window_padding = { left = 18, right = 18, top = 12, bottom = 10 }
config.initial_cols = 130
config.initial_rows = 34
config.adjust_window_size_when_changing_font_size = false
config.native_macos_fullscreen_mode = false

-- Dim inactive panes a bit
config.inactive_pane_hsb = { saturation = 0.8, brightness = 0.65 }

-- Cursor
config.default_cursor_style = 'BlinkingBar'
config.cursor_blink_rate = 550
config.cursor_blink_ease_in = 'Constant'
config.cursor_blink_ease_out = 'Constant'

-- ── Tab bar ─────────────────────────────────────────────
config.use_fancy_tab_bar = false
config.tab_bar_at_bottom = true
config.hide_tab_bar_if_only_one_tab = false
config.tab_max_width = 32
config.show_new_tab_button_in_tab_bar = false

local mocha = {
  base = '#1e1e2e', mantle = '#181825', crust = '#11111b',
  surface0 = '#313244', surface1 = '#45475a', text = '#cdd6f4',
  subtext = '#a6adc8', mauve = '#cba6f7', blue = '#89b4fa',
  pink = '#f5c2e7', green = '#a6e3a1', peach = '#fab387',
  yellow = '#f9e2af', red = '#f38ba8', teal = '#94e2d5', maroon = '#eba0ac',
}

config.colors = {
  tab_bar = { background = 'rgba(0,0,0,0)' },
  split = mocha.mauve,
}

local LEFT = wezterm.nerdfonts.ple_left_half_circle_thick
local RIGHT = wezterm.nerdfonts.ple_right_half_circle_thick

local function tab_title(tab)
  local t = tab.tab_title
  if t and #t > 0 then return t end
  local title = tab.active_pane.title
  return title:gsub('^.*/', '')
end

wezterm.on('format-tab-title', function(tab, _, _, _, hover, max_width)
  local bg = tab.is_active and mocha.mauve or (hover and mocha.surface1 or mocha.surface0)
  local fg = tab.is_active and mocha.crust or mocha.subtext
  local title = wezterm.truncate_right((tab.tab_index + 1) .. ' ' .. tab_title(tab), max_width - 4)
  return {
    { Background = { Color = 'rgba(0,0,0,0)' } }, { Foreground = { Color = bg } }, { Text = ' ' .. LEFT },
    { Background = { Color = bg } }, { Foreground = { Color = fg } },
    { Attribute = { Intensity = tab.is_active and 'Bold' or 'Normal' } }, { Text = title },
    { Background = { Color = 'rgba(0,0,0,0)' } }, { Foreground = { Color = bg } }, { Text = RIGHT },
  }
end)

-- Claude usage: refreshed in the background every 60s (non-blocking), read from a cache file
local HOME = os.getenv 'HOME'
local USAGE_FILE = HOME .. '/.cache/claude-usage.txt'
local usage_last_refresh = 0
local function claude_usage()
  if os.time() - usage_last_refresh >= 60 then
    usage_last_refresh = os.time()
    wezterm.background_child_process { HOME .. '/.local/bin/claude-usage-cache' }
  end
  local f = io.open(USAGE_FILE, 'r')
  if not f then return '' end
  local s = f:read '*l' or ''
  f:close()
  return s
end
config.status_update_interval = 5000

-- 5h-window badge: real limit % saved by ~/.claude/statusline-usage.sh
local RL_FILE = HOME .. '/.cache/claude-ratelimits.json'
local SLICES = {}
for i = 1, 8 do SLICES[i] = wezterm.nerdfonts['md_circle_slice_' .. i] end
-- gradient for the bar cells: teal → green → yellow → peach → red
local GRAD = { mocha.teal, mocha.teal, mocha.green, mocha.green, mocha.yellow,
               mocha.yellow, mocha.peach, mocha.peach, mocha.maroon, mocha.red }

local function five_hour()
  local f = io.open(RL_FILE, 'r')
  if not f then return nil end
  local ok, j = pcall(wezterm.json_parse, f:read '*a')
  f:close()
  if not ok or not j or not j.five_hour then return nil end
  local pct, reset = tonumber(j.five_hour.used_percentage) or 0, tonumber(j.five_hour.resets_at) or 0
  local left = reset - os.time()
  if left <= 0 then pct, left = 0, nil end -- window already rolled over
  return math.max(0, math.min(100, pct)), left
end

local pulse = false
local function window_badge()
  local pct, left = five_hour()
  if not pct then return {} end
  pulse = not pulse
  local color = pct < 50 and mocha.green or pct < 75 and mocha.yellow or pct < 90 and mocha.peach or mocha.red
  local icon
  if pct >= 90 then icon = pulse and wezterm.nerdfonts.md_fire or wezterm.nerdfonts.md_alert_circle
  elseif pct <= 0 then icon = wezterm.nerdfonts.md_checkbox_blank_circle_outline
  else icon = SLICES[math.max(1, math.min(8, math.ceil(pct / 12.5)))] end

  local bg = mocha.surface0
  local cells = {}
  local filled = math.floor(pct / 10 + 0.5)
  for i = 1, 10 do
    table.insert(cells, { Foreground = { Color = i <= filled and GRAD[i] or mocha.surface1 } })
    table.insert(cells, { Text = i <= filled and '▰' or '▱' })
  end

  local out = {
    { Background = { Color = 'rgba(0,0,0,0)' } }, { Foreground = { Color = color } }, { Text = LEFT },
    { Background = { Color = color } }, { Foreground = { Color = mocha.crust } },
    { Attribute = { Intensity = 'Bold' } }, { Text = icon .. ' 5h ' },
    { Background = { Color = bg } }, { Foreground = { Color = color } },
    { Text = string.format(' %d%% ', math.floor(pct + 0.5)) }, { Attribute = { Intensity = 'Normal' } },
  }
  for _, c in ipairs(cells) do table.insert(out, c) end
  table.insert(out, { Foreground = { Color = mocha.subtext } })
  table.insert(out, { Text = left and string.format(' %s %dh%02dm', wezterm.nerdfonts.md_timer_sand,
    left // 3600, (left % 3600) // 60) .. ' ' or ' reset ' })
  table.insert(out, { Background = { Color = 'rgba(0,0,0,0)' } })
  table.insert(out, { Foreground = { Color = bg } })
  table.insert(out, { Text = RIGHT .. '  ' })
  return out
end

-- ── Background modes: Glass ⇄ Clear ⇄ Solid (Cmd+Shift+B / Ctrl+a o / palette) ──
local BG_MODES = {
  { name = 'Glass', icon = wezterm.nerdfonts.md_blur,           color = mocha.mauve, opacity = 0.82, blur = 30 },
  { name = 'Clear', icon = wezterm.nerdfonts.md_image_filter_hdr, color = mocha.teal,  opacity = 0.55, blur = 6 },
  { name = 'Solid', icon = wezterm.nerdfonts.md_moon_waning_crescent, color = mocha.blue, opacity = 1.0, blur = 0 },
}
local bg_mode = {} -- window_id -> index into BG_MODES
local function set_bg_mode(window, idx)
  bg_mode[window:window_id()] = idx
  local m = BG_MODES[idx]
  local o = window:get_config_overrides() or {}
  o.window_background_opacity = m.opacity
  o.macos_window_background_blur = m.blur
  window:set_config_overrides(o)
  window:toast_notification('WezTerm', 'Background: ' .. m.name, nil, 1500)
end
local function cycle_bg(window)
  set_bg_mode(window, (bg_mode[window:window_id()] or 1) % #BG_MODES + 1)
end
local function bg_indicator(window)
  local m = BG_MODES[bg_mode[window:window_id()] or 1]
  return {
    { Background = { Color = 'rgba(0,0,0,0)' } }, { Foreground = { Color = m.color } }, { Text = ' ' .. LEFT },
    { Background = { Color = m.color } }, { Foreground = { Color = mocha.crust } },
    { Attribute = { Intensity = 'Bold' } }, { Text = m.icon .. ' ' .. m.name },
    { Background = { Color = 'rgba(0,0,0,0)' } }, { Foreground = { Color = m.color } }, { Text = RIGHT .. ' ' },
  }
end

-- Command palette (Cmd+Shift+P) entries for picking a mode directly
wezterm.on('augment-command-palette', function(window, _)
  local entries = {}
  for i, m in ipairs(BG_MODES) do
    table.insert(entries, { brief = 'Background: ' .. m.name, icon = 'md_blur',
      action = wezterm.action_callback(function(w) set_bg_mode(w, i) end) })
  end
  return entries
end)

-- "Glass full screen": borderless + maximized normal window, so macOS keeps blurring the wallpaper
-- (real full screen moves the window to its own Space, where the blur/wallpaper are lost)
local glass_full = {}
local function toggle_glass_full(window)
  local id = window:window_id()
  local o = window:get_config_overrides() or {}
  if glass_full[id] then
    glass_full[id] = nil
    o.window_decorations = nil
    window:set_config_overrides(o)
    window:restore()
  else
    glass_full[id] = true
    o.window_decorations = 'RESIZE'
    window:set_config_overrides(o)
    window:maximize()
  end
end

-- Right status: claude usage · workspace · time
wezterm.on('update-right-status', function(window, _)
  window:set_left_status(wezterm.format(bg_indicator(window)))
  local leader = window:leader_is_active() and (wezterm.nerdfonts.md_keyboard .. ' LEADER  ') or ''
  local usage = claude_usage()
  local items = {
    { Foreground = { Color = mocha.peach } }, { Text = leader },
  }
  for _, c in ipairs(window_badge()) do table.insert(items, c) end
  for _, c in ipairs {
    { Foreground = { Color = mocha.green } }, { Text = (usage ~= '' and (wezterm.nerdfonts.md_robot .. ' ' .. usage .. '  ') or '') },
    { Foreground = { Color = mocha.blue } }, { Text = wezterm.nerdfonts.cod_terminal .. ' ' .. window:active_workspace() .. '  ' },
    { Background = { Color = 'rgba(0,0,0,0)' } },
    { Foreground = { Color = mocha.pink } }, { Text = wezterm.nerdfonts.md_clock_outline .. ' ' .. wezterm.strftime '%H:%M' .. '  ' },
  } do table.insert(items, c) end
  window:set_right_status(wezterm.format(items))
end)

-- ── Behaviour ───────────────────────────────────────────
config.scrollback_lines = 10000
config.audible_bell = 'Disabled'
config.window_close_confirmation = 'NeverPrompt'
config.max_fps = 120
config.animation_fps = 60
config.send_composed_key_when_left_alt_is_pressed = false

-- ── Keys (Leader = Ctrl+a) ──────────────────────────────
config.leader = { key = 'a', mods = 'CTRL', timeout_milliseconds = 1000 }
config.keys = {
  -- splits
  { key = '|', mods = 'LEADER|SHIFT', action = act.SplitHorizontal { domain = 'CurrentPaneDomain' } },
  { key = '-', mods = 'LEADER', action = act.SplitVertical { domain = 'CurrentPaneDomain' } },
  { key = 'd', mods = 'CMD', action = act.SplitHorizontal { domain = 'CurrentPaneDomain' } },
  { key = 'd', mods = 'CMD|SHIFT', action = act.SplitVertical { domain = 'CurrentPaneDomain' } },
  -- pane navigation
  { key = 'h', mods = 'LEADER', action = act.ActivatePaneDirection 'Left' },
  { key = 'j', mods = 'LEADER', action = act.ActivatePaneDirection 'Down' },
  { key = 'k', mods = 'LEADER', action = act.ActivatePaneDirection 'Up' },
  { key = 'l', mods = 'LEADER', action = act.ActivatePaneDirection 'Right' },
  { key = 'z', mods = 'LEADER', action = act.TogglePaneZoomState },
  -- live Claude usage dashboard in a right-hand split (Ctrl+a u)
  { key = 'u', mods = 'LEADER', action = act.SplitPane {
      direction = 'Right', size = { Percent = 40 },
      command = { args = { HOME .. '/.local/bin/claude-usage-live', '15' } },
    } },
  -- herdr agent workspace in a new tab (Ctrl+a H)
  { key = 'H', mods = 'LEADER|SHIFT', action = act.SpawnCommandInNewTab {
      args = { '/bin/zsh', '-lc', '/opt/homebrew/bin/herdr' },
    } },
  -- …or in its own tab (Ctrl+a U)
  { key = 'U', mods = 'LEADER|SHIFT', action = act.SpawnCommandInNewTab {
      args = { HOME .. '/.local/bin/claude-usage-live', '15' },
    } },
  -- cheat sheet in a right-hand split (Ctrl+a ?  or  Ctrl+a /), q closes it
  { key = '?', mods = 'LEADER|SHIFT', action = act.SplitPane {
      direction = 'Right', size = { Percent = 50 },
      command = { args = { '/usr/bin/less', '-S', HOME .. '/.config/wezterm/CHEATSHEET.md' } },
    } },
  { key = '/', mods = 'LEADER', action = act.SplitPane {
      direction = 'Right', size = { Percent = 50 },
      command = { args = { '/usr/bin/less', '-S', HOME .. '/.config/wezterm/CHEATSHEET.md' } },
    } },
  { key = 'x', mods = 'LEADER', action = act.CloseCurrentPane { confirm = false } },
  { key = 'w', mods = 'CMD', action = act.CloseCurrentPane { confirm = false } },
  -- background mode: Glass → Clear → Solid
  { key = 'o', mods = 'LEADER', action = wezterm.action_callback(cycle_bg) },
  { key = 'b', mods = 'CMD|SHIFT', action = wezterm.action_callback(cycle_bg) },
  -- glass full screen (keeps blur + wallpaper)
  { key = 'Enter', mods = 'CMD', action = wezterm.action_callback(toggle_glass_full) },
  { key = 'f', mods = 'CTRL|CMD', action = wezterm.action_callback(toggle_glass_full) },
  -- true full screen (hides menu bar, but macOS drops the blur)
  { key = 'f', mods = 'LEADER', action = act.ToggleFullScreen },
  -- rename tab
  { key = ',', mods = 'LEADER', action = act.PromptInputLine {
      description = 'Rename tab:',
      action = wezterm.action_callback(function(window, _, line)
        if line then window:active_tab():set_title(line) end
      end),
    } },
  -- word jumps like a normal mac app
  { key = 'LeftArrow', mods = 'OPT', action = act.SendString '\x1bb' },
  { key = 'RightArrow', mods = 'OPT', action = act.SendString '\x1bf' },
  { key = 'LeftArrow', mods = 'CMD', action = act.SendString '\x01' },
  { key = 'RightArrow', mods = 'CMD', action = act.SendString '\x05' },
  { key = 'Backspace', mods = 'CMD', action = act.SendString '\x15' },
  -- Neovim: Cmd+h/j/k/l are sent as Alt+h/j/k/l, which nvim maps to
  -- "go to split left/down/up/right" (replaces macOS Cmd+H "hide" inside WezTerm)
  { key = 'h', mods = 'CMD', action = act.SendKey { key = 'h', mods = 'ALT' } },
  { key = 'j', mods = 'CMD', action = act.SendKey { key = 'j', mods = 'ALT' } },
  { key = 'k', mods = 'CMD', action = act.SendKey { key = 'k', mods = 'ALT' } },
  { key = 'l', mods = 'CMD', action = act.SendKey { key = 'l', mods = 'ALT' } },
  -- Neovim: Cmd+, toggles the bottom terminal (sent as Alt+,)
  { key = ',', mods = 'CMD', action = act.SendKey { key = ',', mods = 'ALT' } },
  -- Neovim: Shift+Space = back to normal mode. Always sent as its own key code
  -- (CSI 32;2u); otherwise terminals send it as a plain space and Neovim can't see it.
  { key = 'Space', mods = 'SHIFT', action = act.SendString '\x1b[32;2u' },
}

-- Let apps that ask for it (Neovim) tell keys like Shift+Space apart from Space.
-- Apps that don't ask (your shell) are unaffected. Set to false to turn off.
config.enable_kitty_keyboard = true

-- Cmd + right-click anywhere in the window also cycles the background
config.mouse_bindings = {
  { event = { Down = { streak = 1, button = 'Right' } }, mods = 'CMD', action = wezterm.action_callback(cycle_bg) },
}

return config
