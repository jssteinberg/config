return {
	{
		"stevearc/conform.nvim",
		-- event = "BufReadPre", -- or "VeryLazy" for lazy loading
		config = function()
			local conform = require("conform")

			conform.setup({
				formatters_by_ft = {
					lua = { lsp_format = "fallback" },
					-- Conform will run the first available formatter
					javascript = { "prettierd", "prettier", stop_after_first = true },
					typescript = { "prettierd", "prettier", stop_after_first = true },
					svelte = { "prettierd", "prettier", stop_after_first = true },
					astro = { "prettierd", "prettier", stop_after_first = true },
				},
				format_on_save = function(bufnr)
					if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then
						return
					end
					return { timeout_ms = 500, lsp_fallback = true }
				end,
			})

			vim.api.nvim_create_user_command("FormatToggle", function(args)
				local is_global = not args.bang
				if is_global then
					vim.g.disable_autoformat = not vim.g.disable_autoformat
					if vim.g.disable_autoformat then
						vim.notify("Autoformat-on-save disabled globally")
					else
						vim.notify("Autoformat-on-save enabled globally")
					end
				else
					vim.b.disable_autoformat = not vim.b.disable_autoformat
					if vim.b.disable_autoformat then
						vim.notify("Autoformat-on-save disabled for this buffer")
					else
						vim.notify("Autoformat-on-save enabled for this buffer")
					end
				end
			end, {
				desc = "Toggle autoformat-on-save",
				bang = true,
			})
		end,
	},
}
