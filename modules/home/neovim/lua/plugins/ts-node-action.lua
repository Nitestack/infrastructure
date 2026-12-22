---@type LazyPluginSpec
return {
  "ckolkey/ts-node-action",
  dependencies = "nvim-treesitter/nvim-treesitter",
  keys = {
    {
      "J",
      function()
        require("ts-node-action").node_action()
      end,
      desc = "Trigger Node action",
    },
  },
  opts = {},
}
