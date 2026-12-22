---@type LazyPluginSpec
return {
  "stevearc/conform.nvim",
  opts = {
    formatters_by_ft = {
      json = { "prettierd" },
      jsonc = { "prettierd" },
      nu = { "nufmt" },
      yaml = { "prettierd" },
    },
  },
}
