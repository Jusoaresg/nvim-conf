return {
	"neovim/nvim-lspconfig",
	dependencies = {
		{
			"williamboman/mason.nvim",
			opts = {
				PATH = "append", -- Prefer tools supplied by Nix or the system environment.
				registries = {
					"github:mason-org/mason-registry",
					"github:Crashdummyy/mason-registry",
				},
			},
		},
		"williamboman/mason-lspconfig.nvim",
		"WhoIsSethDaniel/mason-tool-installer.nvim",
		"j-hui/fidget.nvim",
	},
	config = function()
		local lua_libraries = { "${3rd}/love2d/library" }
		for _, path in ipairs({
			"~/.bin/sources/lsp/lua/cc-tweaked/",
			"~/.bin/defold/defold_api/",
		}) do
			local expanded_path = vim.fn.expand(path)
			if vim.fn.isdirectory(expanded_path) == 1 then
				table.insert(lua_libraries, expanded_path)
			end
		end

		local servers = {
			pyright = {},
			gopls = {},

			-- HTML
			html = {
				settings = {
					html = {
						format = {
							templating = true,
							wrapLineLength = "120",
							wrapAttributes = "auto",
						},
					},
				},
			},

			emmet_language_server = {
				filetypes = {
					"css",
					"eruby",
					"html",
					"javascript",
					"javascriptreact",
					"less",
					"sass",
					"typescript",
					"scss",
					"svelte",
					"pug",
					"typescriptreact",
					"vue",
					"templ",
				},
			},

			-- CSS
			cssls = {},
			cssmodules_ls = {},
			css_variables = {},

			-- ESLINT
			eslint = {},

			-- JSON - JQ
			jsonls = {},
			jqls = {},

			-- Java
			jdtls = {},

			-- DOCKER
			docker_compose_language_service = {},
			dockerls = {},

			clangd = {},

			lua_ls = {
				settings = {
					Lua = {
						runtime = {
							version = "LuaJIT",
						},
						diagnostics = {
							globals = {
								"vim",
								"require",
							},
						},
						completion = {
							callSnippet = "Replace",
						},
						-- You can toggle below to ignore Lua_LS's noisy `missing-fields` warnings
						-- diagnostics = { disable = { 'missing-fields' } },

						workspace = {
							checkThirdParty = false,
							telemetry = { enable = false },
							library = lua_libraries,
						},
						telemetry = {
							enable = false,
						},
					},
				},
			},
		}
		local capabilities = require("blink.cmp").get_lsp_capabilities()
		vim.lsp.config("*", { capabilities = capabilities })

		local ensure_installed = {}
		for name, settings in pairs(servers) do
			vim.lsp.config(name, settings)
			table.insert(ensure_installed, {
				name,
				condition = function()
					local cmd = vim.lsp.config[name].cmd
					return vim.fn.executable(name) == 0
						and (type(cmd) ~= "table" or type(cmd[1]) ~= "string" or vim.fn.executable(cmd[1]) == 0)
				end,
			})
		end
		table.insert(ensure_installed, {
			"stylua",
			condition = function()
				return vim.fn.executable("stylua") == 0
			end,
		})

		-- Mason is configured once through its dependency opts, including the Roslyn registry.
		require("mason-lspconfig").setup({
			automatic_enable = { exclude = { "rust_analyzer" } },
		})

		require("mason-tool-installer").setup({
			ensure_installed = ensure_installed,
		})

		vim.api.nvim_create_autocmd("LspAttach", {
			group = vim.api.nvim_create_augroup("config-lsp-attach", { clear = true }),
			callback = function(event)
				local map = function(keys, func, desc)
					vim.keymap.set("n", keys, func, { buffer = event.buf, desc = "LSP: " .. desc })
				end

				-- Rename the variable under your cursor.
				--  Most Language Servers support renaming across files, etc.
				map("<leader>cR", vim.lsp.buf.rename, "[C]ode [R]ename")

				-- Execute a code action, usually your cursor needs to be on top of an error
				-- or a suggestion from your LSP for this to activate.
				map("<leader>ca", vim.lsp.buf.code_action, "[C]ode [A]ction")

				map("K", vim.lsp.buf.hover, "Hover Documentation")

				map("<leader>ci", vim.lsp.buf.implementation, "[C]ode [I]mplementation")
				map("<leader>cr", vim.lsp.buf.references, "[C]ode [R]eferences")

				map("<leader>cD", vim.lsp.buf.declaration, "[C]ode [D]eclaration")
				map("<leader>cd", vim.lsp.buf.definition, "[C]ode [D]efinition")

				-- The following two autocommands are used to highlight references of the
				-- word under your cursor when your cursor rests there for a little while.
				--    See `:help CursorHold` for information about when this is executed
				--
				-- When you move your cursor, the highlights will be cleared (the second autocommand).
				local client = vim.lsp.get_client_by_id(event.data.client_id)
				if client and client.server_capabilities.documentHighlightProvider then
					vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
						buffer = event.buf,
						callback = vim.lsp.buf.document_highlight,
					})

					vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
						buffer = event.buf,
						callback = vim.lsp.buf.clear_references,
					})
				end
			end,
		})

		-- User commands
		vim.api.nvim_create_user_command("LspInfo", "checkhealth vim.lsp", {
			desc = "Show LSP Info",
		})

		vim.api.nvim_create_user_command("LspLog", function(_)
			local state_path = vim.fn.stdpath("state")
			local log_path = vim.fs.joinpath(state_path, "lsp.log")

			vim.api.nvim_cmd({ cmd = "edit", args = { log_path } }, {})
		end, {
			desc = "Show LSP log",
		})
		-- Enable PATH-provided servers too; rust-analyzer is owned by rustaceanvim.
		vim.lsp.enable(vim.tbl_keys(servers))
	end,
}
