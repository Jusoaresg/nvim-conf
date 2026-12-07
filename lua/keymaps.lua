-- NOTE: My general vim keymaps
vim.keymap.set("n", "<C-d>", "<C-d>zz")
vim.keymap.set("n", "<C-u>", "<C-u>zz")
vim.keymap.set("n", "<C-b>", "") -- Remap to nothing the ctrl-b

vim.keymap.set("i", "<M-BS>", "<C-w>")

--NOTE: Remove marker key obs
vim.keymap.set("n", "<C-S-M>", "")

-- NOTE: Map to move lines up and down
--vim.keymap.set("v", "J", ":m '>+1<CR>gv=gv")
--vim.keymap.set("v", "K", ":m '<-2<CR>gv=gv")

-- Set highlight on search, but clear on pressing <Esc> in normal mode
vim.opt.hlsearch = true
vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR>")

-- Diagnostic keymaps
vim.keymap.set("n", "[d", vim.diagnostic.goto_prev, { desc = "Go to previous [D]iagnostic message" })
vim.keymap.set("n", "]d", vim.diagnostic.goto_next, { desc = "Go to next [D]iagnostic message" })
vim.keymap.set("n", "<leader>e", vim.diagnostic.open_float, { desc = "Show diagnostic [E]rror messages" })
vim.keymap.set("n", "<leader>q", vim.diagnostic.setloclist, { desc = "Open diagnostic [Q]uickfix list" })

-- INFO: My keymaps
-- Killing actual buffer
vim.keymap.set("n", "<leader>bk", "<cmd>bd<CR>", { desc = "Kill current buffer" })
if vim.fn.has("unix") == 1 then
	vim.keymap.set("n", "<leader>ax", function()
		local path = vim.api.nvim_buf_get_name(0)
		if path == "" then
			vim.notify("Save the buffer before making it executable", vim.log.levels.WARN)
			return
		end

		local result = vim.system({ "chmod", "+x", "--", path }, { text = true }):wait()
		if result.code ~= 0 then
			vim.notify("chmod failed: " .. vim.trim(result.stderr or ""), vim.log.levels.ERROR)
		end
	end, { silent = true, desc = "Executable" })
end

-- Exit terminal mode in the builtin terminal with a shortcut that is a bit easier
-- for people to discover. Otherwise, you normally need to press <C-\><C-n>, which
-- is not what someone will guess without a bit more experience.
--
-- NOTE: This won't work in all terminal emulators/tmux/etc. Try your own mapping
-- or just use <C-\><C-n> to exit terminal mode
vim.keymap.set("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })

-- Keybinds to make split navigation easier.
--  Use CTRL+<hjkl> to switch between windows
--
--  See `:help wincmd` for a list of all window commands
vim.keymap.set("n", "<C-h>", "<C-w><C-h>", { desc = "Move focus to the left window" })
vim.keymap.set("n", "<C-l>", "<C-w><C-l>", { desc = "Move focus to the right window" })
vim.keymap.set("n", "<C-j>", "<C-w><C-j>", { desc = "Move focus to the lower window" })
vim.keymap.set("n", "<C-k>", "<C-w><C-k>", { desc = "Move focus to the upper window" })

--NOTE: Code identation
vim.keymap.set("n", "<leader>ba", "=G", { desc = "[B]uffer Align" })
