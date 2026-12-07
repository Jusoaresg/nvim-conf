# Neovim configuration

Linux-first configuration, with native Windows compatibility adjustments. NixOS is the primary environment. Native Windows validation is still pending.

## Neovim and configuration directory

Use Neovim **0.12 or newer**. The initial reference version is **0.12.4**; use the same version on both systems when comparing behavior. The locked Rustaceanvim and Tree-sitter versions require Neovim 0.12, and the configuration loads its bundled Undotree package.

Place this repository's contents in the directory shown by:

```vim
:lua print(vim.fn.stdpath("config"))
```

The defaults are `~/.config/nvim` on Linux and `%LOCALAPPDATA%\nvim` on Windows. `XDG_CONFIG_HOME` and `NVIM_APPNAME` can change these locations. Existing home-relative Lua library paths are kept when they exist, including symbolic links.

## Dependencies

All executables are resolved through `PATH`; no `/usr/bin` or Nix store paths are hard-coded.

| Feature | Requirements |
| --- | --- |
| Plugin installation | Git and access to the configured Git repositories |
| File and text search | ripgrep (`rg`) and `fzf`; use fzf >= 0.52.1 |
| Building/updating Tree-sitter parsers | `tree-sitter` CLI >= 0.26.1, `curl`, `tar`, and a C compiler |
| Blink native matcher | Cargo/Rust and the platform's compiler/linker; this configuration builds it from source |
| Lua formatting | `stylua` |
| JavaScript formatting | `prettierd` or `prettier`, including project-local installations |
| Nix formatting | `nixfmt`, optional when editing Nix files |
| Rust editing | Cargo, rustc and rust-analyzer from a compatible toolchain; include Rust sources for standard library analysis |
| Rust debugging | `codelldb` or an LLDB DAP executable; discovered through PATH or Mason |
| Other language servers | Their runtimes as needed: Node.js/npm, Go, Java, Python, or .NET |

Existing parsers from Neovim's runtime or Nix are reused. Missing supported parsers are requested asynchronously when their filetype is opened, provided the parser installation tools are available. The initial parser list remains Bash, C, HTML, Lua, LuaDoc, Markdown, Vim and Vimdoc. A failed request is not automatically retried for that language in the same session; fix the dependency and use `:TSInstall <language>` or restart Neovim. Ruby keeps regex highlighting and does not use Tree-sitter indentation.

Mason manages editor tools, not complete language toolchains. This configuration preserves its extra Roslyn registry, appends its executables to PATH, and skips LSP tool installation when the corresponding executable is already available. Rustaceanvim owns rust-analyzer; Mason-LSPConfig does not enable a second Rust client. The debugger installer still requests netcoredbg and codelldb through Mason.

## NixOS

Supply tools through your existing NixOS, Home Manager or project dev-shell configuration. Keep your current Neovim package and add missing tools to the environment from which you launch it. Typical package names include `git`, `ripgrep`, `fzf`, `tree-sitter`, `curl`, `gnutar`, `gcc` and `stylua`; ensure your selected nixpkgs revision supplies the versions listed above.

For Rust, use your existing Nix toolchain or a project dev shell that also supplies rust-analyzer and Rust sources. Cargo and a linker are needed for Blink even when you are editing another language.

Generic Linux binaries downloaded by Mason may not run directly on NixOS. Prefer Nix-packaged equivalents on PATH; if you already use `nix-ld`, it can help with generic binaries, but this repository does not change that system setting. Avoid replacing Nix paths or copying executables into `/usr/bin`.

## Native Windows

1. Install the reference Neovim version, Git, ripgrep and fzf, and make their executables available on PATH.
2. Put the repository in `%LOCALAPPDATA%\nvim`, or your actual `stdpath("config")` directory.
3. For Mason, provide PowerShell, GNU tar and a supported archive extractor such as 7-Zip. Check `:checkhealth mason` for the tools detected on your machine.
4. For parser builds, install the Tree-sitter CLI (not the npm package) and a C toolchain. For Blink's Cargo build with the standard MSVC Rust toolchain, provide the Visual Studio C++ Build Tools and Windows SDK. If your compiler is exposed only in a developer terminal, launch Neovim from that terminal.
5. Install the runtimes for the languages you actually use. For a rustup-managed Rust installation, add `rust-analyzer` and `rust-src` to the toolchain used by the project.
6. Launch Neovim, let the initial plugin installation/builds finish, and run the diagnostics below. Corporate network access must allow the Git repositories and package downloads you use.

No global shell override is required. The Unix-only executable-permission shortcut is absent on Windows. Rust debugger paths are detected by Rustaceanvim instead of assuming `.so` libraries. Configure your terminal's font and shortcuts if Powerline separators or Alt mappings render or behave differently.

Do not copy compiled Linux plugins or parsers to Windows. Install/build them separately and share the configuration and `lazy-lock.json`. On an existing plugin installation, `:Lazy restore` restores the locked plugin revisions; avoid `:Lazy update` when comparing platforms.

## Diagnostics and validation

```vim
:checkhealth custom
:checkhealth mason
:checkhealth nvim-treesitter
:checkhealth vim.lsp
:ConformInfo
```

`:checkhealth custom` reports the Neovim version, actual paths, search tools, build dependencies, platform-specific Mason helpers and optional language tools. Warnings about unused languages do not require installing their runtimes. Clipboard support is handled by Neovim's platform provider; inspect `:checkhealth vim.provider` if sharing the clipboard fails.

For each platform, verify startup, file navigation, file/text searches, snippets, clipboard, format-on-save and the LSPs you use. Include a project path containing spaces. For Rust, check runnables and a debugger breakpoint. Test Tree-sitter from an empty data directory as well as with existing parsers. Native Windows compatibility should only be considered verified after this pass succeeds on Windows.

The NixOS checks passed for real plugin startup, theme, Undotree, Blink, Oil, C# snippets, StyLua formatting, and real Lua/Rust/C# LSP connections. Lua diagnostics and hover and C# hover were exercised; Rust retained one client and its dedicated mappings. CodeLLDB discovered on PATH hit a breakpoint in a compiled Rust fixture. Fresh parser installation was exercised with a temporary Nix shell and isolated data, including automatic HTML highlighting after compilation. Installed plugins were reused for the startup checks, with update checks and automatic tool installers disabled in the test harness.

The Rust fixture required test-only linker overrides: the current local Cargo/toolchain environment referenced a missing `clang` and a stale Nix LLD wrapper. No global Cargo or NixOS settings were changed. Clipboard and terminal shortcut behavior, a complete fresh Windows installation, and Windows debugging remain manual checks on the target machine.
