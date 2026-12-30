-- vim: ts=2 sw=2 noet:
-- Main config file

-- Begin of the noctalia stuff

hl.on("hyprland.start", function()
	hl.exec_cmd("noctalia")
end)

hl.config({
	general = {
		gaps_in = 5,
		gaps_out = 10,
	},

	decoration = {
		rounding = 17,
		rounding_power = 2,

		shadow = {
			enabled = true,
			range = 4,
			render_power = 3,
			color = "0xee1a1a1a",
		},

		blur = {
			enabled = true,
			size = 4,
			passes = 2,
			brightness = 0.85,
			special = true,
			ignore_opacity = true,
		},
	},
})

hl.layer_rule({
	name = "noctalia",
	match = {
		namespace = "^noctalia-(bar-.+|notification|dock|panel|attached-panel|osd|window-switcher)$",
	},
	no_anim = true,
	ignore_alpha = 0.5,
	blur = true,
	blur_popups = true,
})

local mainMod = "SUPER"
local ipc = "noctalia msg "

-- Core binds
hl.bind(mainMod .. "+Space", hl.dsp.exec_cmd(ipc .. "panel-toggle launcher"))
hl.bind(mainMod .. "+comma", hl.dsp.exec_cmd(ipc .. "settings-toggle"))
hl.bind("ALT + Tab", hl.dsp.exec_cmd(ipc .. "window-switcher"))

-- Media keys
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd(ipc .. "media toggle"))
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd(ipc .. "volume-up"), { repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd(ipc .. "volume-down"), { repeating = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd(ipc .. "volume-mute"))
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("hyprctl hyprsunset gamma +1%"), { repeating = true })
hl.bind("SHIFT + XF86MonBrightnessUp", hl.dsp.exec_cmd(ipc .. "brightness-up eDP-1 1%"), { repeating = true })
hl.bind("CONTROL + XF86MonBrightnessUp", hl.dsp.exec_cmd("brightness.sh increase"))
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("hyprctl hyprsunset gamma -1%"), { repeating = true })
hl.bind("SHIFT + XF86MonBrightnessDown", hl.dsp.exec_cmd(ipc .. "brightness-down eDP-1 1%"), { repeating = true })
hl.bind("CONTROL + XF86MonBrightnessDown", hl.dsp.exec_cmd("brightness.sh decrease"))
hl.bind("XF86Sleep", hl.dsp.exec_cmd("systemctl sleep"))

-- Noctalia Settings
hl.window_rule({
	match = { class = "dev.noctalia.Noctalia" },
	float = true,
	size = { 1080, 920 },
})

-- Custom stuff starts here

local vars = require("vars")
local fun = require("helpers")

---@param bind_table table<HL.LayoutNamespace, HL.Dispatcher>
---@return fun()
local function layout_bind(bind_table)
	return function()
		local workspace = hl.get_active_special_workspace() or hl.get_active_workspace()
		if not workspace then
			return
		end

		local layout = workspace.tiled_layout

		if bind_table[layout] then
			hl.dispatch(bind_table[layout])
		end
	end
end

hl.monitor({
	output = vars.mainMonitorDesc,
	mode = "1920x1080@144.03Hz",
	position = "0x0",
	scale = 1.20,
	vrr = 0,
})
hl.monitor({
	output = vars.secondaryMonitorDesc,
	mode = "1920x1080@60.00Hz",
	position = "1600x0",
	scale = 1,
})
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

hl.config({
	xwayland = {
		force_zero_scaling = true,
	},
	input = {
		kb_layout = "us",
		kb_variant = "de_se_fi",
		kb_model = "pc105",
		kb_options = "lv3:ralt_switch,fkeys:basic_13-24",
		kb_rules = "evdev",
		numlock_by_default = true,
		follow_mouse = 1,
		sensitivity = 0, -- 0 means no modification.
		touchpad = {
			natural_scroll = true,
			scroll_factor = 0.25,
		},
	},
	cursor = {
		no_hardware_cursors = 1,
	},
	general = {
		layout = "scrolling",
	},
	dwindle = {
		preserve_split = true,
	},
})

hl.device({
	name = "logitech-g203-lightsync-gaming-mouse",
	sensitivity = -0.5,
})
hl.device({
	name = "keychron--keychron-link--keyboard",
	kb_layout = "us",
	kb_variant = "de_se_fi",
	kb_model = "pc104",
	kb_options = "lv3:ralt_switch,fkeys:basic_13-24",
	kb_rules = "evdev",
})

-- Gestures
hl.gesture({
	fingers = 3,
	direction = "horizontal",
	action = "workspace",
})

-- Applications
hl.bind(mainMod .. " + R", hl.dsp.exec_cmd(vars.terminal))
hl.bind(mainMod .. " + SHIFT + R", hl.dsp.exec_cmd(vars.terminal .. "--title=Ghostty-Floating"))
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(vars.fileManager))

-- Window / Session controls
hl.bind(mainMod .. " + C", hl.dsp.window.close())
hl.bind(mainMod .. " + SHIFT + C", hl.dsp.window.kill())
hl.bind(mainMod .. " + M", hl.dsp.exec_cmd(ipc .. "panel-toggle session"))
hl.bind(mainMod .. " + Q", hl.dsp.exec_cmd(ipc .. "panel-toggle launcher"))
hl.bind(mainMod .. " + N", hl.dsp.exec_cmd(ipc .. "panel-toggle control-center notifications"))
hl.bind(mainMod .. " + L", hl.dsp.exec_cmd(ipc .. "session lock"))
hl.bind(mainMod .. " + CONTROL + V", hl.dsp.exec_cmd(ipc .. "panel-toggle clipboard"))

hl.bind(mainMod .. " + V", hl.dsp.window.float())
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ action = "toggle", mode = "maximized" }))
hl.bind(mainMod .. " + SHIFT + F", hl.dsp.window.fullscreen({ action = "toggle", mode = "fullscreen" }))

hl.bind(
	mainMod .. " + J",
	layout_bind({
		scrolling = hl.dsp.layout("center"), -- Scrolling: swap column with left one
		dwindle = hl.dsp.layout("togglesplit"), -- Dwindle: swap window split
		monocle = hl.dsp.layout("cycleprev"), -- Monocle and master: cycle prev window
		master = hl.dsp.layout("cycleprev"),
	})
)

hl.bind(mainMod .. " + ALT + V", function()
	local window = hl.get_active_window()
	if not window then
		return
	end

	hl.dispatch(hl.dsp.window.cycle_next({
		floating = not window.floating,
		tiled = window.floating,
	}))
end, { description = "Switch focus between tiled and floating windows" })

-- Move focus with mainMod + arrow keys
hl.bind(mainMod .. " + LEFT", hl.dsp.focus({ direction = "l" }))
hl.bind(mainMod .. " + RIGHT", hl.dsp.focus({ direction = "r" }))
hl.bind(mainMod .. " + UP", hl.dsp.focus({ direction = "u" }))
hl.bind(mainMod .. " + DOWN", hl.dsp.focus({ direction = "d" }))

-- Switch workspaces with mainMod + [0-9]
for index, workspace in ipairs(vars.workspaces) do
	hl.bind(mainMod .. " + " .. index - 1, hl.dsp.focus({ workspace = workspace }))
end

-- Move active window to a workspace with mainMod + SHIFT + [0-9]
for index, workspace in ipairs(vars.workspaces) do
	hl.bind(mainMod .. " + SHIFT + " .. index - 1, hl.dsp.window.move({ workspace = workspace }))
end

-- Move windows with the keyboard
hl.bind(mainMod .. " + SHIFT + LEFT", hl.dsp.window.move({ direction = "l" }))
hl.bind(mainMod .. " + SHIFT + RIGHT", hl.dsp.window.move({ direction = "r" }))
hl.bind(mainMod .. " + SHIFT + UP", hl.dsp.window.move({ direction = "u" }))
hl.bind(mainMod .. " + SHIFT + DOWN", hl.dsp.window.move({ direction = "d" }))

-- Resize with Keyboard
hl.bind(mainMod .. " + CONTROL + LEFT", hl.dsp.window.resize({ x = -50, y = 0, relative = true }), { repeating = true })
hl.bind(mainMod .. " + CONTROL + RIGHT", hl.dsp.window.resize({ x = 50, y = 0, relative = true }), { repeating = true })
hl.bind(mainMod .. " + CONTROL + UP", hl.dsp.window.resize({ x = 0, y = -50, relative = true }), { repeating = true })
hl.bind(mainMod .. " + CONTROL + DOWN", hl.dsp.window.resize({ x = 0, y = 50, relative = true }), { repeating = true })

-- Move with Keyboard (just a bit)
hl.bind(
	mainMod .. " + CONTROL + SHIFT + LEFT",
	hl.dsp.window.move({ x = -50, y = 0, relative = true }),
	{ repeating = true }
)
hl.bind(
	mainMod .. " + CONTROL + SHIFT + RIGHT",
	hl.dsp.window.move({ x = 50, y = 0, relative = true }),
	{ repeating = true }
)
hl.bind(
	mainMod .. " + CONTROL + SHIFT + UP",
	hl.dsp.window.move({ x = 0, y = -50, relative = true }),
	{ repeating = true }
)
hl.bind(
	mainMod .. " + CONTROL + SHIFT + DOWN",
	hl.dsp.window.move({ x = 0, y = 50, relative = true }),
	{ repeating = true }
)

-- Special workspace (scratchpad)
hl.bind(mainMod .. " + S", hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

-- Move / resize windows with mainMod + LMB/RMB
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Cycle layout
hl.bind(mainMod .. " + TAB", function()
	local layouts = { "scrolling", "dwindle", "master", "monocle" }
	local next_layout

	local workspace = hl.get_active_special_workspace() or hl.get_active_workspace()
	if not workspace then
		return
	end

	for i = 1, #layouts do
		if layouts[i] == workspace.tiled_layout then
			next_layout = layouts[i % #layouts + 1]
			goto dispatch
		end
	end

	::dispatch::
	hl.workspace_rule({ workspace = workspace.addressable_name, layout = next_layout })
end)

-- Custom stuff
hl.bind("CONTROL + SHIFT + S", hl.dsp.exec_cmd("take-screenshot.sh area"))
hl.bind("CONTROL + SHIFT + ALT + S", hl.dsp.exec_cmd("take-screenshot.sh screen"))

-- Touchpad toggle From https://github.com/Maviya13/hyprlandlua-touchpad-toggle/blob/4795ada9f9c816887663da3efc1060a1ed95f932/README.md
local touchpad = true

hl.bind("XF86TouchpadToggle", function()
	touchpad = not touchpad

	hl.device({
		name = "asup1205:00-093a:2003-touchpad",
		enabled = touchpad,
	})

	if touchpad then
		hl.exec_cmd("notify-send 'Touchpad Enabled'")
	else
		hl.exec_cmd("notify-send 'Touchpad Disabled'")
	end
end)

-- Workspace rules

hl.workspace_rule({
	workspace = "1",
	monitor = vars.mainMonitorDesc,
	default = true,
})
hl.workspace_rule({
	workspace = "2",
	monitor = vars.secondaryMonitorDesc,
	default = true,
})

-- Wondowrules

hl.window_rule({
	name = "floating-tui-settings",
	match = {
		class = "(impala)|(bluetui)|(wiremix)",
	},
	suppress_event = "fullscreen maximize",
	float = true,
	center = true,
	size = { 960, 540 }, -- qHD resolution
})
hl.window_rule({
	name = "zen-Picture-in-Picture",
	match = {
		class = "zen",
		initial_title = "Picture-in-Picture",
	},

	float = true,
})
hl.window_rule({
	name = "floating-terminal",
	match = {
		initial_title = "Ghostty-Floating",
	},
	float = true,
	center = true,
	size = "960 540",
})

hl.window_rule({
	name = "thunderbird-new-message",
	match = {
		class = "thunderbird",
		initial_title = "Write:.*",
	},

	float = true,
})

hl.window_rule({
	name = "steam-settings",
	match = {
		class = "steam",
		initial_title = "Steam Settings",
	},

	float = true,
})

hl.window_rule({
	name = "supress-kitty-fullscreen",
	match = {
		class = "kitty",
	},
	suppress_event = "fullscreen maximize",
})

local excludeRegex = excludeRegexValues(vars.excludedSteamGames)
hl.window_rule({
	name = "steam-games",
	match = {
		initial_class = "^(steam_app_)" .. excludeRegex .. "(\\d+)$",
	},

	float = true,
	fullscreen = true,
	maximize = false,
	center = true,
	border_size = 0,
	rounding = 0,
	content = "game",
	keep_aspect_ratio = true,
})

hl.window_rule({
	name = "non-floating-maximise-border-color",
	match = {
		float = false,
		fullscreen_state_internal = 1,
	},

	border_color = "rgb(FF0000)",
	border_size = 2,
})

hl.window_rule({
	name = "no-maximise-border",
	match = {
		float = true,
		fullscreen_state_internal = 1,
	},

	border_size = 0,
})
