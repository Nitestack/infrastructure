-- ╭─────────────────────────────────────────────────────────╮
-- │ Options                                                 │
-- ╰─────────────────────────────────────────────────────────╯

local opt = vim.opt

opt.formatoptions = "jqlnt"
opt.helplang = "de"
opt.swapfile = false
opt.softtabstop = 2
opt.spelllang = { "en_us", "de_de" }
opt.breakindent = true
opt.showbreak = "󰌒 "
opt.wrap = true

opt.whichwrap:append("<>[]hl")
opt.breakat:remove({ ":", "/", "-" }) -- For Tailwind CSS wraps
opt.shortmess:append({
  a = true, -- append `l`, `m`, `r`, `w` abbreviations
  A = true, -- don't give the "ATTENTION" message when an existing swap file is found
})

vim.g.lazyvim_check_order = false

for _, provider in ipairs({ "perl", "ruby", "node", "python3" }) do
  vim.g["loaded_" .. provider .. "_provider"] = 0
end

if os.getenv("WSL_DISTRO_NAME") ~= nil then
  local paste =
    [[powershell.exe -NoLogo -NoProfile -c [Console]::Out.Write($(Get-Clipboard -Raw).tostring().replace("`r", ""))]]
  vim.g.clipboard = {
    name = "WslClipboard",
    copy = { ["+"] = "clip.exe", ["*"] = "clip.exe" },
    paste = { ["+"] = paste, ["*"] = paste },
    cache_enabled = 0,
  }
end

if vim.env.SSH_TTY then
  vim.g.clipboard = "osc52"
end
