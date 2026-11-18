local M = {}

M.add_filetypes = function()
	vim.filetype.add({
		extension = {
			mdoc = "markdown",
			mdx = "markdown",
			postcss = "css",
		},
		filename = {
			viebrc = "vim",
			[".viebrc"] = "vim",
		}
	})
end

return M
