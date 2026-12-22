-- ╭─────────────────────────────────────────────────────────╮
-- │ JSON                                                    │
-- ╰─────────────────────────────────────────────────────────╯

vim.keymap.set("n", "o", function()
  return vim.api.nvim_get_current_line():find("[^,{[]$") and "A,<cr>" or "o"
end, { buffer = 0, expr = true })
