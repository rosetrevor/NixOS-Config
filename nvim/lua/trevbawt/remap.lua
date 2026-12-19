vim.g.mapleader = " "
vim.keymap.set("n", "<leader>pv", vim.cmd.Ex)
-- vim.keymap.set("n", "<C-C>", '"*y :let @+=@*<CR>')
-- vim.keymap.set("n", "<C-V>", '"+P')

vim.keymap.set('n', '<c-h>', '<cmd>TmuxNavigateLeft<cr>')
vim.keymap.set('n', '<c-j>', '<cmd>TmuxNavigateDown<cr>')
vim.keymap.set('n', '<c-k>', '<cmd>TmuxNavigateUp<cr>')
vim.keymap.set('n', '<c-l>', '<cmd>TmuxNavigateRight<cr>')

vim.keymap.set("v", "<", "<gv")
vim.keymap.set("v", ">", ">gv")

for _, lhs in ipairs({ "<C-/>", "<C-_>" }) do
  vim.keymap.set("n", lhs, function()
    require("Comment.api").toggle.linewise.current()
  end, { desc = "Toggle comment line" })
  vim.keymap.set("x", lhs, "<Plug>(comment_toggle_linewise_visual)", { desc = "Toggle comment selection" })
end

vim.keymap.set("n", "<leader>gb", "<C-o>", { desc = "Go back (jumplist)" })
vim.keymap.set("n", "<leader>gf", "<C-i>", { desc = "Go forward (jumplist)" })

vim.keymap.set("n", "<leader>bn", ":bnext<CR>", { desc = "Next buffer" })
vim.keymap.set("n", "<leader>bp", ":bprev<CR>", { desc = "Previous buffer" })
vim.keymap.set("n", "<leader>bd", ":bdelete<CR>", { desc = "Delete buffer" })

local builtin = require('telescope.builtin')
vim.keymap.set('n', '<leader>fa', builtin.find_files, { desc = 'Find files' })
vim.keymap.set('n', '<leader>ff', builtin.git_files, { desc = 'Git files' })
vim.keymap.set('n', '<leader>grep', builtin.live_grep, { desc = 'Live grep' })
vim.keymap.set('n', '<leader>buf', builtin.buffers, { desc = 'Buffers' })
vim.keymap.set('n', '<leader>fh', builtin.help_tags, { desc = 'Help tags' })
vim.keymap.set('n', '<leader>fs', builtin.lsp_document_symbols, { desc = 'Document symbols' })
vim.keymap.set('n', '<leader>fw', builtin.lsp_workspace_symbols, { desc = 'Workspace symbols' })

vim.keymap.set("n", "<C-s>", ":w<CR>", { desc = "Save file" })
vim.keymap.set("n", "<leader>q", ":q<CR>", { desc = "Quit" })
vim.keymap.set("n", "<leader>qa", ":qa<CR>", { desc = "Quit all" })

