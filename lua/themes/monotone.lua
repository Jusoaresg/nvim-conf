local function transparency()
	vim.api.nvim_set_hl(0, "Normal", { bg = "none" })
	vim.api.nvim_set_hl(0, "NormalFloat", { bg = "none" })
	vim.api.nvim_set_hl(0, "NormalNC", { bg = "none" })

	vim.api.nvim_set_hl(0, "CursorLine", { bg = "none" })
	vim.api.nvim_set_hl(0, "CursorLineNr", { bg = "none" })
	vim.api.nvim_set_hl(0, "CursorColumn", { bg = "none" })
end

return {
	{
		"shatur/neovim-ayu",
		config = function()
			require("ayu").setup({
				mirage = false,
				terminal = false,

				overrides = {
					Normal = { bg = "None" },
					NormalFloat = { bg = "none" },
					ColorColumn = { bg = "None" },
					SignColumn = { bg = "None" },
					Folded = { bg = "None" },
					FoldColumn = { bg = "None" },
					CursorLine = { bg = "None" },
					CursorColumn = { bg = "None" },
					VertSplit = { bg = "None" },
				},
			})
			vim.cmd("colorscheme ayu-dark")
			transparency()
		end,
	},
	{
		"savq/melange-nvim",
		-- config = function()
		-- 	vim.cmd("colorscheme melange")
		-- 	transparency()
		-- end,
	},
	{
		-- "Lokaltog/vim-monotone",
	},
}
