return {
	-- Completion menu
	{
		"saghen/blink.cmp",
		event = "InsertEnter",
		-- use a release tag to download pre-built binaries
		version = "1.*",
		opts = {
			cmdline = { enabled = false },
			completion = {
				ghost_text = { enabled = false },
				-- Don't select by default, auto insert on selection
				list = { selection = { preselect = false, auto_insert = true } },
				accept = { auto_brackets = { enabled = true }, },
				menu = {
					draw = {
						columns = { { "label", "label_description", gap = 1 }, { "kind", "source_name" } },
					},
				},
				documentation = {
					auto_show = true,
					auto_show_delay_ms = 500,
				}
			},
			sources = {
				per_filetype = { lua = { inherit_defaults = true, "lazydev" } },
				providers = {
					lazydev = { name = "LazyDev", module = "lazydev.integrations.blink", score_offset = 100 },
					-- Reset fallback to always show buffer completion, defaults to `{ 'buffer' }`
					lsp = { fallbacks = {} }
				}
			},
			keymap = {
				preset = "none",
				["<CR>"] = { "accept", "fallback" },
				["<s-tab>"] = { "select_prev", "fallback" },
				["<tab>"] = { "select_next", "fallback" },
				["<C-c>"] = { "hide", "fallback" },
				["<c-s>"] = { "snippet_forward", "fallback" },
				["<c-b>"] = { "snippet_backward", "fallback" },
			}
		},
	},
}
