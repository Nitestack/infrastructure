-- ╭─────────────────────────────────────────────────────────╮
-- │ Autocmds & User Commands                                │
-- ╰─────────────────────────────────────────────────────────╯

local function setup_shell()
  if vim.opt.shell:get():match("nu$") ~= nil then
    vim.opt.shellcmdflag = "--login --stdin --no-newline -c"
    vim.opt.shellpipe =
      "| complete | update stderr { ansi strip } | tee { get stderr | save --force --raw %s } | into record"
    vim.opt.shellquote = ""
    vim.opt.shellredir = "out+err> %s"
    vim.opt.shelltemp = false
    vim.opt.shellxescape = ""
    vim.opt.shellxquote = ""
  else
    vim.opt.shellcmdflag = "-c"
    vim.opt.shellpipe = "2>&1 | tee"
    vim.opt.shellquote = ""
    vim.opt.shellredir = ">%s 2>&1"
    vim.opt.shelltemp = true
    vim.opt.shellxescape = ""
    vim.opt.shellxquote = ""
  end
end

if vim.opt.shell:get():match("nu$") ~= nil then
  setup_shell()
end

vim.api.nvim_create_autocmd("BufWritePre", {
  group = vim.api.nvim_create_augroup("remove_trailing_whitespace", { clear = true }),
  pattern = "*",
  command = [[%s/\s\+$//e]],
})

vim.api.nvim_create_autocmd("BufWinEnter", {
  callback = function()
    vim.opt.formatoptions:remove({ "c", "r", "o" })
  end,
})

vim.api.nvim_create_autocmd("OptionSet", {
  pattern = "shell",
  callback = setup_shell,
})

vim.api.nvim_create_user_command("ClearRegisters", function()
  local regs = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789/-"
  for r in regs:gmatch(".") do
    vim.fn.setreg(r, {})
  end
  vim.notify("Registers cleared!", vim.log.levels.INFO, { title = "Editor" })
end, {})
