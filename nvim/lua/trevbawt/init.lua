require("trevbawt.remap")

vim.api.nvim_create_autocmd("FileType", {
  pattern = "python",
  callback = function()
    local opts = { buffer = true, silent = true }

    vim.keymap.set({ "n", "i" }, "<C-CR>", function()
      vim.cmd("silent! write")
      
      local name = vim.fn.expand("%:t")
      local inner = string.format("uv run %s", vim.fn.shellescape(name))
      vim.fn.system(string.format("tmux send-keys -t '{down-of}' %s Enter", vim.fn.shellescape(inner)))
    end, opts)
  end,
})
