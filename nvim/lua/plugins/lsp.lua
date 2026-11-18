return {
	-- LSP client auto stop/start
	{
		"zeioth/garbage-day.nvim",
		dependencies = "neovim/nvim-lspconfig",
		event = "VeryLazy",
	},
	-- ESLint
	-- {
	-- 	"esmuellert/nvim-eslint",
	-- 	ft = {
	-- 		"javascript",
	-- 		"typescript",
	-- 		"javascriptreact",
	-- 		"typescriptreact",
	-- 		"svelte",
	-- 		"astro",
	-- 	},
	-- },
	-- Base LSP config
	{
		"mason-org/mason-lspconfig.nvim",
		dependencies = {
			{ "mason-org/mason.nvim", opts = {} },
			"neovim/nvim-lspconfig",
		},
		config = function()
			local map = vim.keymap.set

			-- mason.nvim has no ensure_installed; install non-LSP tools via the registry
			local registry = require("mason-registry")
			registry.refresh(function()
				for _, name in ipairs({ "prettierd" }) do
					local ok, pkg = pcall(registry.get_package, name)
					if ok and not pkg:is_installed() then pkg:install() end
				end
			end)
			require("mason-lspconfig").setup({
				automatic_enable = true,
				ensure_installed = {
					"astro", "copilot", "cssls", "css_variables", "eslint", "jsonls", "lua_ls",
					"pyright", "svelte", "tailwindcss", "ts_ls", "vimls", "vue_ls",
				},
			})

			-- On attach
			vim.api.nvim_create_autocmd("LspAttach", {
				callback = function(args)
					-- Disable document_color (Neovim 0.12 bug: integer overflow on some CSS colors)
					vim.lsp.document_color.enable(false, { buf = args.buf })
					-- Unset 'formatexpr'
					vim.bo[args.buf].formatexpr = nil
					-- Unmap some default mappings
					pcall(function()
						vim.keymap.del("n", "K", { buffer = args.buf })
						vim.keymap.del("n", "<c-s>", { buffer = args.buf })
					end)
					-- Auto signature help when typing ( or , (silent if no signatures returned)
					vim.api.nvim_create_autocmd("InsertCharPre", {
						buffer = args.buf,
						callback = function()
							local char = vim.v.char
							if char ~= "(" and char ~= "," then return end
							local buf = args.buf
							vim.defer_fn(function()
								if vim.fn.mode() ~= "i" then return end
								local client = vim.iter(vim.lsp.get_clients({ bufnr = buf })):find(function(c)
									local sig = c.server_capabilities.signatureHelpProvider
									return sig and vim.tbl_contains(sig.triggerCharacters or {}, char)
								end)
								if not client then return end
								local params = vim.lsp.util.make_position_params(0, client.offset_encoding)
								vim.lsp.buf_request_all(buf, "textDocument/signatureHelp", params, function(results)
									if vim.fn.mode() ~= "i" then return end
									local merged, ctx_client_id
									for cid, res in pairs(results) do
										if res.result and res.result.signatures and #res.result.signatures > 0 then
											if not merged then
												merged = vim.deepcopy(res.result)
												ctx_client_id = cid
											else
												vim.list_extend(merged.signatures, res.result.signatures)
											end
										end
									end
									if not merged then return end
									local handler = vim.lsp.handlers["textDocument/signatureHelp"]
									handler(nil, merged, {
										method = "textDocument/signatureHelp",
										client_id = ctx_client_id,
										bufnr = buf,
									}, { focusable = false })
								end)
							end, 0)
						end,
					})
				end,
			})

			-- Global mappings
			map("n", "<cr>", function() require("lsp-hover").hover() end)
			map("n", "gd", vim.lsp.buf.definition)
			map("n", "gD", vim.lsp.buf.declaration)
			map("n", "gq", function() vim.lsp.buf.format({ async = false }) end)
			map("x", "gq", function() vim.lsp.buf.format({ async = true }) end)
			vim.diagnostic.config({
				jump = { on_jump = function() vim.diagnostic.open_float({ focus = false }) end },
			})
			map("n", "<c-j>", function() vim.diagnostic.jump({ count = 1 }) end)
			map("n", "<c-k>", function() vim.diagnostic.jump({ count = -1 }) end)
			map("n", "<leader>la", vim.lsp.buf.code_action)

			-- Rename paired tags together
			vim.lsp.linked_editing_range.enable()

			-- Inline (ghost text) completion, needs a server that provides it
			vim.lsp.inline_completion.enable()
			map("i", "<c-f>", function()
				if not vim.lsp.inline_completion.get() then return "<c-f>" end
			end, { expr = true })
			map("i", "<c-j>", function() vim.lsp.inline_completion.select({ count = 1 }) end)
			map("i", "<c-k>", function() vim.lsp.inline_completion.select({ count = -1 }) end)
		end,
	},
}
