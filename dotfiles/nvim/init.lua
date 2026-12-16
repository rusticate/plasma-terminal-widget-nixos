-- Minimal config: pinkish transparent theme (see colors/pinkish.vim)
vim.opt.termguicolors = true
vim.opt.number = true
vim.cmd.colorscheme("pinkish")

-- ---------------------------------------------------------------------
-- Friendly keys, for people used to nano or a "normal" editor.
-- Vim's own keys keep working; these are added on top.
-- ---------------------------------------------------------------------
vim.opt.mouse = "a" -- click to move the cursor, drag to select, wheel to scroll
vim.opt.confirm = true -- ":q" asks to save modified files instead of refusing
vim.opt.scrolloff = 3 -- keep 3 lines visible above/below the cursor

-- Save: Ctrl+S, or Ctrl+O like nano's "Write Out".
vim.keymap.set({ "n", "i", "v" }, "<C-s>", "<cmd>write<cr>", { desc = "Save file" })
vim.keymap.set({ "n", "i", "v" }, "<C-o>", "<cmd>write<cr>", { desc = "Save file (nano-style)" })

-- Quit: Ctrl+X like nano's "Exit", or Ctrl+Q. `confirm` makes it ask
-- whether to save first, so nothing is lost by accident.
vim.keymap.set({ "n", "i", "v" }, "<C-x>", "<cmd>quitall<cr>", { desc = "Quit (asks to save)" })
vim.keymap.set({ "n", "i", "v" }, "<C-q>", "<cmd>quitall<cr>", { desc = "Quit (asks to save)" })

-- Undo / redo with Ctrl+Z / Ctrl+Y instead of suspending the editor.
vim.keymap.set({ "n", "i", "v" }, "<C-z>", "<cmd>undo<cr>", { desc = "Undo" })
vim.keymap.set({ "n", "i", "v" }, "<C-y>", "<cmd>redo<cr>", { desc = "Redo" })
