local wezterm = require "wezterm"
local act = wezterm.action
local config = {}
if wezterm.config_builder then config = wezterm.config_builder() end

-- CONFIG OPTIONS

config.initial_rows = 40
config.initial_cols = 140
config.window_background_opacity = .95
config.font_size = 14
config.line_height = 1.1
config.use_dead_keys = false
config.window_decorations = "RESIZE"
config.window_padding = { left = 0, right = 0, top = 0, bottom = 0 }
-- Tab bar
config.hide_tab_bar_if_only_one_tab = false
config.tab_bar_at_bottom = false
config.use_fancy_tab_bar = false
-- Fix non-US Mac keyboard layout
config.send_composed_key_when_left_alt_is_pressed = true
-- Leader key
config.leader = { key = "z", mods = "CTRL", timeout_milliseconds = 1000 }
-- Key bindings
config.keys = {
	{ key = "p",     mods = "SUPER|SHIFT", action = act.ActivateCommandPalette },
	{ key = "C",     mods = "SUPER",       action = act.CopyTo "ClipboardAndPrimarySelection" },
	{ key = "V",     mods = "SUPER",       action = act.PasteFrom "Clipboard" },
	{ key = "f",     mods = "SUPER|CTRL",  action = wezterm.action.ToggleFullScreen },
	{ key = "v",     mods = "LEADER|CTRL", action = wezterm.action.SplitPane { direction = "Right" } },
	{ key = "s",     mods = "LEADER|CTRL", action = wezterm.action.SplitPane { direction = "Down" } },
	{ key = "h",     mods = "LEADER|CTRL", action = act.ActivatePaneDirection "Left", },
	{ key = "l",     mods = "LEADER|CTRL", action = act.ActivatePaneDirection "Right", },
	{ key = "k",     mods = "LEADER|CTRL", action = act.ActivatePaneDirection "Up", },
	{ key = "j",     mods = "LEADER|CTRL", action = act.ActivatePaneDirection "Down", },
	{ key = "-",     mods = "SUPER",       action = wezterm.action.DecreaseFontSize },
	{ key = "+",     mods = "SUPER",       action = wezterm.action.IncreaseFontSize },
	{ key = "x",     mods = "LEADER|CTRL", action = act.RotatePanes "Clockwise" },
	-- Same pane bindings without the leader (matches ghostty)
	{ key = "v",     mods = "SUPER|CTRL",  action = act.SplitPane { direction = "Right" } },
	{ key = "s",     mods = "SUPER|CTRL",  action = act.SplitPane { direction = "Down" } },
	{ key = "h",     mods = "SUPER|CTRL",  action = act.ActivatePaneDirection "Left" },
	{ key = "l",     mods = "SUPER|CTRL",  action = act.ActivatePaneDirection "Right" },
	{ key = "k",     mods = "SUPER|CTRL",  action = act.ActivatePaneDirection "Up" },
	{ key = "j",     mods = "SUPER|CTRL",  action = act.ActivatePaneDirection "Down" },
	{ key = "x",     mods = "SUPER|CTRL",  action = act.RotatePanes "Clockwise" },
	{ key = "h",     mods = "CMD",         action = wezterm.action.HideApplication },
	-- Newline in prompt (e.g. Claude Code)
	{ key = "Enter", mods = "SHIFT",       action = act.SendString "\x1b\r" },
	-- option cmd h - hide all other windows
	-- { key = "h", mods = "ALT|SUPER",   action = wezterm.action.HideOtherApplications },
	{
		key = ",",
		mods = "SUPER",
		action = wezterm.action.SpawnCommandInNewTab({
			cwd = os.getenv("WEZTERM_CONFIG_DIR"),
			args = { os.getenv("SHELL"), "-c", "$EDITOR $WEZTERM_CONFIG_FILE" },
		}),
	},
	{
		key = "l",
		mods = "SUPER",
		action = wezterm.action.ActivateLastTab,
	},
	-- Keymap to open a wezterm window running nvim
	{
		key = "e",
		mods = "SUPER",
		action = wezterm.action_callback(function(_, pane)
			local cwd = pane:get_current_working_dir()
			if cwd then
				cwd = cwd.file_path
			else
				cwd = os.getenv("HOME")
			end

			-- Check if pane is running vim/nvim and has a file open
			local nvim_file = nil
			local proc_name = pane:get_foreground_process_name()
			local user_vars = pane:get_user_vars()

			if proc_name and proc_name:match("nvim") then
				if user_vars and user_vars.nvim_file and user_vars.nvim_file ~= "" then
					local f = io.open(user_vars.nvim_file, "r")
					if f then
						f:close()
						nvim_file = user_vars.nvim_file
					end
				end
			end

			-- Build nvim command with optional file argument
			local nvim_cmd = "nvim -c 'colorscheme default'"
			if nvim_file and nvim_file ~= "" then
				nvim_cmd = nvim_cmd .. " " .. wezterm.shell_quote_arg(nvim_file)
			end

			-- Get screen info to center the window
			local screen = wezterm.gui.screens().active
			local screen_width = screen.width
			local screen_height = screen.height

			-- Calculate approximate window dimensions
			-- Font size is 14, line height is 1.1
			local char_width = 14 * 0.6 -- approximate character width
			local char_height = 14 * 1.1 -- line height
			local window_width = 140 * char_width
			local window_height = 40 * char_height

			-- Calculate center position
			local x = math.floor((screen_width - window_width) / 2)
			local y = math.floor((screen_height - window_height) / 2)

			local tab, new_pane, new_window = wezterm.mux.spawn_window({
				cwd = cwd,
				args = { os.getenv("SHELL"), "-l", "-c", nvim_cmd },
			})

			-- Set position and padding after spawning
			if new_window then
				new_window:gui_window():set_position(x, y)
				new_window:gui_window():set_config_overrides({
					window_padding = {
						left = 0,
						right = 0,
						top = 0,
						bottom = 0,
					},
				})
			end
		end),
	},
}

-- SESSION

-- Mux server keeps windows, tabs, panes and their processes alive when the GUI quits
config.unix_domains = { { name = "unix" } }
config.default_gui_startup_args = { "connect", "unix" }

-- Resurrect saves the layout to disk, so it can be rebuilt when the mux server
-- starts with no session alive (e.g. after a reboot)
local resurrect = wezterm.plugin.require "https://github.com/MLFlexer/resurrect.wezterm"

wezterm.on("resurrect.state_manager.periodic_save.finished", function()
	resurrect.state_manager.write_current_state(wezterm.mux.get_active_workspace(), "workspace")
end)

-- Save and restore only in the mux server (no gui module there), as it owns the
-- panes. The timer is scheduled here and not in mux-startup, since timers are
-- dropped when the config is reloaded.
if not wezterm.gui then
	resurrect.state_manager.periodic_save { interval_seconds = 5 * 60, save_workspaces = true }
end

wezterm.on("mux-startup", function()
	resurrect.state_manager.resurrect_on_gui_startup()
end)

-- COLORS

config.colors = {
	tab_bar = {
		background = "#0c0a19",
		active_tab = { bg_color = "#0c0a19", fg_color = "#ffffff", intensity = "Bold" },
		inactive_tab = { bg_color = "#0c0a19", fg_color = "#7d78a1", },
		new_tab = { bg_color = "#0c0a19", fg_color = "#7d78a1", },
	},

	foreground = "#e9f5e6",
	-- background = "#0c0a19",
	background = "black",
	split = "#342c6d",
	cursor_bg = "#80bc5c",
	cursor_fg = "#000000",
	selection_fg = "#ffffff",
	selection_bg = "#985cbc",
	-- Specifies the border color of the cursor when the cursor style is set to Block,
	-- or the color of the vertical or horizontal bar when the cursor style is set to
	-- Bar or Underline.
	cursor_border = "#add89f",
	-- The color of the scrollbar "thumb"; the portion that represents the current viewport
	scrollbar_thumb = "#afc5c7",

	ansi = {
		"#1a1636",
		"#bc675c",
		"#80bc5c",
		"#bc985c",
		"#5c80bc",
		"#685cbc",
		"#5cb1bc",
		"#afc5c7",
	},
	brights = {
		"#7d78a1",
		"#d8a69f",
		"#add89f",
		"#d0d89f",
		"#9fb4d8",
		"#a69fd8",
		"#9fd1d8",
		"#e9f5e6",
	},

	-- Arbitrary colors of the palette in the range from 16 to 255
	indexed = { [136] = "#e1a138" },

	-- Since: 20220319-142410-0fcdea07
	-- When the IME, a dead key or a leader key are being processed and are effectively
	-- holding input pending the result of input composition, change the cursor
	-- to this color to give a visual cue about the compose state.
	compose_cursor = "orange",

	-- Colors for copy_mode and quick_select
	-- available since: 20220807-113146-c2fee766
	-- In copy_mode, the color of the active text is:
	-- 1. copy_mode_active_highlight_* if additional text was selected using the mouse
	-- 2. selection_* otherwise
	-- copy_mode_active_highlight_bg = { Color = "#000000" },
	-- use `AnsiColor` to specify one of the ansi color palette values
	-- (index 0-15) using one of the names "Black", "Maroon", "Green",
	--  "Olive", "Navy", "Purple", "Teal", "Silver", "Grey", "Red", "Lime",
	-- "Yellow", "Blue", "Fuchsia", "Aqua" or "White".
	copy_mode_inactive_highlight_bg = { AnsiColor = "Yellow" },
	copy_mode_inactive_highlight_fg = { AnsiColor = "Black" },
	copy_mode_active_highlight_bg = { Color = "#80bc5c" },
	copy_mode_active_highlight_fg = { AnsiColor = "White" },

	quick_select_label_bg = { Color = "peru" },
	quick_select_label_fg = { Color = "#ffffff" },
	quick_select_match_bg = { Color = "#3877e1" },
	quick_select_match_fg = { Color = "#ffffff" },
}

return config
