-- ╭─────────────────────────────────────────────────────────╮
-- │ Vim Help                                                │
-- ╰─────────────────────────────────────────────────────────╯

if
  vim.startswith(vim.fn.expand("%") --[[@as string]], vim.env.VIMRUNTIME) or vim.bo.readonly
then
  vim.keymap.set("n", "<CR>", "<C-]>", { buffer = 0, desc = "Jump to topic under the cursor" })
  vim.keymap.set("n", "<BS>", "<C-T>", { buffer = 0, desc = "Jump back to where you came from" })
end
