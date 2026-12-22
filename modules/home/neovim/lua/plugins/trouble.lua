---@type LazyPluginSpec
return {
  "folke/trouble.nvim",
  ---@module "trouble"
  ---@type trouble.Config
  opts = {
    focus = true,
    icons = {
      kinds = require("config.icons").padded_kinds(),
    },
  },
}
