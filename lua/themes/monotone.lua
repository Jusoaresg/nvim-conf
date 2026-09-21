local function transparency()
	vim.api.nvim_set_hl(0, "Normal", { bg = "none" })
	vim.api.nvim_set_hl(0, "NormalFloat", { bg = "none" })
	vim.api.nvim_set_hl(0, "NormalNC", { bg = "none" })

	vim.api.nvim_set_hl(0, "CursorLine", { bg = "none" })
	vim.api.nvim_set_hl(0, "CursorLineNr", { bg = "none" })
	vim.api.nvim_set_hl(0, "CursorColumn", { bg = "none" })
end

return {
	-- "Lokaltog/vim-monotone",
	"savq/melange-nvim",
	config = function()
		vim.cmd("colorscheme melange")
		transparency()
	end,
}
