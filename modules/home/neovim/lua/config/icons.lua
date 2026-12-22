-- ╭─────────────────────────────────────────────────────────╮
-- │ Icons                                                   │
-- ╰─────────────────────────────────────────────────────────╯

local M = {}

M.kinds = {
  Array = "",
  Boolean = "",
  Class = "",
  Color = "",
  Constant = "",
  Constructor = "",
  Enum = "",
  EnumMember = "",
  Event = "",
  Field = "",
  File = "",
  Folder = "",
  Function = "",
  Interface = "",
  Key = "",
  Keyword = "",
  Method = "",
  Module = "",
  Namespace = "",
  Null = "󰟢",
  Number = "",
  Object = "",
  Operator = "",
  Package = "",
  Property = "",
  Reference = "",
  Snippet = "",
  String = "",
  Struct = "",
  Text = "",
  TypeParameter = "",
  Unit = "",
  Value = "",
  Variable = "",
}

function M.padded_kinds()
  return vim.tbl_map(function(icon)
    return icon .. " "
  end, M.kinds)
end

return M
