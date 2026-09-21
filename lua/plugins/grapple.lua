return {
	"cbochs/grapple.nvim",
	opts = {
		scope = "git", -- Salva as tags isoladas por repositório Git
		icons = false, -- Desativa ícones (layout texto limpo)
		status = {
			icons = false,
		},
	},
	event = { "BufReadPost", "BufNewFile" },
	cmd = "Grapple",
	keys = {
		{ "<leader>m", "<cmd>Grapple toggle_tags<cr>", desc = "Grapple: Menu de Tags" },
		{ "<leader>M", "<cmd>Grapple open_loaded command=fzf<cr>", desc = "Grapple: Tags no FZF" },
		{ "<leader>ma", "<cmd>Grapple toggle<cr>", desc = "Grapple: Fixar/Desfixar Arquivo" },
		{ "]m", "<cmd>Grapple cycle_tags next<cr>", desc = "Grapple: Próxima Tag" },
		{ "[m", "<cmd>Grapple cycle_tags prev<cr>", desc = "Grapple: Tag Anterior" },
	},
}
