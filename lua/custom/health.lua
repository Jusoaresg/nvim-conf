local function check_executable(name, required, purpose)
	local path = vim.fn.exepath(name)
	if path ~= "" then
		vim.health.ok(name .. ": " .. path)
		return true
	end
	local report = required and vim.health.error or vim.health.warn
	report(name .. " not found on PATH (" .. purpose .. ")")
	return false
end

local function check_any(names, purpose)
	for _, name in ipairs(names) do
		if vim.fn.executable(name) == 1 then
			vim.health.ok(name .. ": " .. vim.fn.exepath(name) .. " (" .. purpose .. ")")
			return
		end
	end
	vim.health.warn("Missing " .. purpose .. ": " .. table.concat(names, " / "))
end

return {
	check = function()
		vim.health.start("Neovim configuration")
		if vim.fn.has("nvim-0.12") == 1 then
			vim.health.ok("Neovim " .. tostring(vim.version()) .. " (requires >= 0.12)")
		else
			vim.health.error("Neovim >= 0.12 is required by this configuration and its locked plugins")
		end
		vim.health.info("System: " .. vim.uv.os_uname().sysname)
		vim.health.info("Config: " .. vim.fn.stdpath("config"))
		vim.health.info("Data: " .. vim.fn.stdpath("data"))
		for _, tool in ipairs({ "git", "rg", "fzf" }) do
			check_executable(tool, true, "plugin installation and search")
		end

		vim.health.start("Tree-sitter parser installation")
		if check_executable("tree-sitter", false, "only needed to build or update parsers") then
			local result = vim.system({ "tree-sitter", "--version" }, { text = true }):wait(3000)
			local version = vim.version.parse(result.stdout or "")
			if result.code == 0 and version and vim.version.ge(version, { 0, 26, 1 }) then
				vim.health.ok("tree-sitter-cli >= 0.26.1")
			else
				vim.health.warn("tree-sitter-cli >= 0.26.1 is required to build parsers")
			end
		end
		check_executable("curl", false, "parser downloads")
		check_executable("tar", false, "parser extraction; Mason requires GNU tar")
		check_any({ vim.env.CC or "cc", "gcc", "clang", "cl" }, "C compiler for parsers and native builds")
		vim.health.info("Parsers already supplied by the Neovim runtime or Nix do not need rebuilding")

		vim.health.start("Mason installation helpers")
		if vim.fn.has("win32") == 1 then
			check_any({ "pwsh", "powershell" }, "PowerShell for Mason")
			check_any({ "7z", "7zz", "peazip", "archiver", "winzip", "WinRAR" }, "archive extraction for Mason")
		else
			check_executable("unzip", false, "Mason package extraction")
			check_executable("gzip", false, "Mason package extraction")
		end
		if vim.uv.fs_stat("/etc/NIXOS") then
			vim.health.info("NixOS: prefer Nix-packaged tools or a dev shell; generic Mason binaries may need nix-ld")
		end
		vim.health.info("Run :checkhealth mason for the package manager's full diagnostics")

		vim.health.start("Optional language tools")
		vim.health.info("Only install tools for languages you use; the current Blink build requires Cargo and a linker")
		for _, tool in ipairs({ "cargo", "rustc", "rust-analyzer", "node", "npm", "go", "java", "dotnet" }) do
			check_executable(tool, false, "language runtime or build tool")
		end
		check_any({ "python3", "python" }, "Python for tools that require it")
		check_any(
			{ "codelldb", "lldb-dap", "lldb-vscode" },
			"Rust debugger (optional; Mason codelldb is also supported)"
		)

		vim.health.start("Formatters")
		check_executable("stylua", false, "Lua formatting")
		check_any({ "prettierd", "prettier" }, "JavaScript formatter (a project-local installation also works)")
		check_executable("nixfmt", false, "optional Nix formatting")
		vim.health.info("Run :ConformInfo to see available formatters for the current buffer")
	end,
}
