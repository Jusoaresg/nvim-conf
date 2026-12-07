return {
	"mrcjkb/rustaceanvim",
	version = "^9",
	ft = { "rust" },
	lazy = false,
	config = function()
		local mason_registry = require("mason-registry")

		-- Configura o adapter do codelldb instalado pelo Mason
		local codelldb = mason_registry.get_package("codelldb")
		local extension_path = codelldb:get_install_path() .. "/extension/"
		local codelldb_path = extension_path .. "adapter/codelldb"
		local liblldb_path = extension_path .. "lldb/lib/liblldb.so"

		local cfg = require("rustaceanvim.config")

		vim.g.rustaceanvim = {
			dap = {
				adapter = cfg.get_codelldb_adapter(codelldb_path, liblldb_path),
			},
			server = {
				on_attach = function(_, bufnr)
					-- Keymaps úteis exclusivos do Rustaceanvim
					local map = function(mode, lhs, rhs, desc)
						vim.keymap.set(mode, lhs, rhs, { silent = true, buffer = bufnr, desc = desc })
					end

					map("n", "<leader>ca", function()
						vim.cmd.RustLsp("codeAction")
					end, "Rust: Code Action")

					map("n", "<leader>cd", function()
						vim.cmd.RustLsp("debuggables")
					end, "Rust: Debuggables (DAP)")

					map("n", "<leader>cr", function()
						vim.cmd.RustLsp("runnables")
					end, "Rust: Runnables")

					map("n", "<leader>ce", function()
						vim.cmd.RustLsp("explainError")
					end, "Rust: Explain Error")

					map("n", "K", function()
						vim.cmd.RustLsp({ "hover", "actions" })
					end, "Rust: Hover Actions")
				end,
				default_settings = {
					["rust-analyzer"] = {
						checkOnSave = true,
						check = {
							command = "check",
							extraArgs = { "--target-dir", "target/analyzer" },
							allTargets = false,
						},
						procMacro = {
							enable = true,
						},
						cargo = {
							buildScripts = {
								enable = true,
							},
						},
						imports = {
							granularity = {
								group = "module",
							},
							prefix = "self",
						},
						diagnostics = {
							enable = true,
						},
					},
				},
			},
		}
	end,
}
