return {
	-- Fuzzy finder
	{
		"echasnovski/mini.pick",
		version = false,
		cmd = "Pick",
		config = function()
			local pick = require("mini.pick")
			pick.setup({
				source = { show = pick.default_show },
				mappings = {
					toggle_preview = "<C-p>",
					move_down      = "<C-j>",
					move_up        = "<C-k>",
					mark_all       = "<C-a>",
					choose_marked  = "<C-q>",
				},
				window = {
					config = function()
						local height = math.floor(0.618 * vim.o.lines)
						local width = math.max(vim.o.columns - 4, 1)
						return {
							anchor = "NW", height = height, width = width,
							row = math.floor(0.5 * (vim.o.lines - height)),
							col = math.floor(0.5 * (vim.o.columns - width)),
						}
					end,
				},
			})
		end
	},
	-- Extra pickers (oldfiles, etc.)
	{
		"echasnovski/mini.extra",
		version = false,
		keys = {
			{ "<leader>r", function() require("mini.extra").pickers.oldfiles({ current_dir = true }) end, desc = "Recent files (cwd)" },
		},
	},
}
