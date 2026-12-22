-- ╭─────────────────────────────────────────────────────────╮
-- │ Keymaps                                                 │
-- ╰─────────────────────────────────────────────────────────╯

local map = vim.keymap.set

map({ "n", "v" }, "D", [["_d]], { desc = "Delete without copying into register", silent = true })
map("n", "<leader>wh", "<C-W>t <C-W>K", { desc = "Horizontal to Vertical", silent = true })
map("n", "<leader>wv", "<C-W>t <C-W>H", { desc = "Vertical to Horizontal", silent = true })
map("n", "dd", function()
  return vim.api.nvim_get_current_line():match("^%s*$") and [["_dd]] or "dd"
end, { desc = "Delete line", expr = true, silent = true })
map("n", "x", [["_x]], { desc = "Delete character without copying into register", silent = true })
map("v", "$", "g_", { desc = "End of line (ignore whitespace)", silent = true })

vim.api.nvim_create_autocmd("FileType", {
  pattern = "sh",
  callback = function(event)
    map("n", "<leader>bx", function()
      vim.cmd("!chmod +x %")
    end, { buffer = event.buf, desc = "Make script executable", silent = true })
  end,
})

for _, key in ipairs({
  "<S-h>",
  "<S-l>",
  "[b",
  "]b",
  "<leader>bb",
  "<leader>`",
  "<leader>bd",
  "<leader>bD",
  "<leader>fn",
  "<leader>ft",
  "<leader>fT",
}) do
  vim.keymap.del("n", key)
end
vim.keymap.del({ "i", "x", "n", "s" }, "<C-s>")
