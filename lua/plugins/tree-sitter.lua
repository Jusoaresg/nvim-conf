return {
	"nvim-treesitter/nvim-treesitter",
	lazy = false,
	build = ":TSUpdate",
	dependencies = {
		{
			"nvim-treesitter/nvim-treesitter-context",
			opts = {
				enable = true, -- Habilita o plugin
				max_lines = 5, -- Máximo de linhas de contexto
				trim_scope = "outer", -- Ou "inner"
				mode = "cursor", -- Pode ser "topline" também
				separator = "-", -- Você pode definir um separador como "─"
				zindex = 20,
				on_attach = nil,
			},
		},
	},
	config = function()
		local treesitter = require("nvim-treesitter")
		treesitter.setup({})
		local available = {}
		for _, lang in ipairs(treesitter.get_available()) do
			available[lang] = true
		end
		local requested = {}

		local function start(buf, lang)
			if not vim.api.nvim_buf_is_valid(buf) or vim.treesitter.language.get_lang(vim.bo[buf].filetype) ~= lang then
				return
			end
			if pcall(vim.treesitter.start, buf, lang) then
				if vim.bo[buf].filetype == "ruby" then
					vim.bo[buf].syntax = "ruby"
				else
					vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
				end
			end
		end

		local function ensure(lang)
			-- Reuse parsers from the runtime, including those supplied by Nix.
			if not lang or not available[lang] or requested[lang] then
				return
			end
			local ok, loaded = pcall(vim.treesitter.language.add, lang)
			if ok and loaded then
				return
			end
			for _, tool in ipairs({ "tree-sitter", "curl", "tar" }) do
				if vim.fn.executable(tool) == 0 then
					return -- :checkhealth nvim-treesitter explains missing build tools.
				end
			end
			requested[lang] = true
			treesitter.install({ lang }):await(function(err, success)
				vim.schedule(function()
					if err or not success then
						vim.notify("Tree-sitter: could not install " .. lang .. "; see :messages", vim.log.levels.WARN)
						return
					end
					-- Refresh runtime lookup after creating the parser directory on first install.
					vim.opt.runtimepath:prepend(vim.fs.joinpath(vim.fn.stdpath("data"), "site"))
					for _, buf in ipairs(vim.api.nvim_list_bufs()) do
						start(buf, lang)
					end
				end)
			end)
		end

		local function attach(buf)
			local lang = vim.treesitter.language.get_lang(vim.bo[buf].filetype)
			if lang then
				start(buf, lang)
				ensure(lang)
			end
		end

		vim.api.nvim_create_autocmd("FileType", {
			group = vim.api.nvim_create_augroup("config-treesitter", { clear = true }),
			callback = function(event)
				attach(event.buf)
			end,
		})
		for _, buf in ipairs(vim.api.nvim_list_bufs()) do
			attach(buf)
		end
		for _, lang in ipairs({ "bash", "c", "html", "lua", "luadoc", "markdown", "vim", "vimdoc" }) do
			ensure(lang)
		end
	end,
}
