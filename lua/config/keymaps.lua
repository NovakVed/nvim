-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- (Python run/REPL keys live in lua/plugins/python.lua, LeetCode keys in lua/plugins/leetcode.lua,
--  switching values and surround in lua/plugins/editing.lua)
--
-- Everything below matches the IdeaVim setup, so Android Studio and Neovim feel the same.

local map = vim.keymap.set

-- Leave insert mode by typing jk quickly (same as Esc).
map("i", "jk", "<Esc>", { desc = "Exit insert mode" })

-- Moving
map({ "n", "x", "o" }, "H", "^", { desc = "Start of line" })
map({ "n", "x", "o" }, "L", "g_", { desc = "End of line" })
map("n", "<C-d>", "<C-d>zz", { desc = "Half page down (centred)" })
map("n", "<C-u>", "<C-u>zz", { desc = "Half page up (centred)" })
map("n", "n", "'Nn'[v:searchforward].'zzzv'", { expr = true, desc = "Next search result (centred)" })
map("n", "N", "'nN'[v:searchforward].'zzzv'", { expr = true, desc = "Previous search result (centred)" })

-- Switching open files: H and L used to do this ([b and ]b still work too)
map("n", "gj", "<cmd>bprevious<cr>", { desc = "Previous buffer" })
map("n", "gk", "<cmd>bnext<cr>", { desc = "Next buffer" })

-- Editing
map("n", "U", "<C-r>", { desc = "Redo" })
map("n", "J", "mzJ`z", { desc = "Join lines, keep the cursor" })
map("n", "zj", "<cmd>call append(line('.'), '')<cr>", { desc = "Empty line below" })
map("n", "zk", "<cmd>call append(line('.') - 1, '')<cr>", { desc = "Empty line above" })
map("n", "==", "ggVG", { desc = "Select everything" })
map("x", "=", "=gv", { desc = "Indent, keep the selection" })
map("x", "J", ":move '>+1<cr>gv=gv", { silent = true, desc = "Move selection down" })
map("x", "K", ":move '<-2<cr>gv=gv", { silent = true, desc = "Move selection up" })
map("x", "//", [["sy/\V<C-r>=escape(@s, '/\')<cr><cr>]], { desc = "Search for the selection" })
map({ "n", "x" }, "<leader>y", '"+y', { desc = "Copy to the system clipboard" })
map({ "n", "x" }, "<leader>p", '"+p', { desc = "Paste from the system clipboard" })

-- Code
map("n", "gi", function()
  Snacks.picker.lsp_implementations()
end, { desc = "Go to implementation" })
map("n", "gt", function()
  Snacks.picker.lsp_type_definitions()
end, { desc = "Go to type definition" })
map("n", "<leader>re", vim.lsp.buf.rename, { desc = "Rename" })
map({ "n", "x" }, "<leader>fo", function()
  LazyVim.format({ force = true })
end, { desc = "Format" })

-- Finding
map("n", "-", function()
  Snacks.explorer({ cwd = LazyVim.root() })
end, { desc = "File explorer" })
map("n", "<leader>fa", function()
  LazyVim.pick("live_grep")()
end, { desc = "Find text in project" })
map("n", "<leader>fs", function()
  Snacks.picker.lsp_symbols({ filter = LazyVim.config.kind_filter })
end, { desc = "File structure" })
map("n", "<leader>fu", function()
  Snacks.picker.lsp_references()
end, { desc = "Find usages" })

-- Windows
map("n", "<leader>\\", "<C-w>v", { desc = "Split window right" })
