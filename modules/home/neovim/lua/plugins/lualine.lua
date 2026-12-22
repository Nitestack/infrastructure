---@type LazyPluginSpec
return {
  "nvim-lualine/lualine.nvim",
  opts = function(_, opts)
    opts.options = opts.options or {}
    opts.options.theme = "catppuccin-nvim"
    opts.options.component_separators = { left = "", right = "" }
    opts.options.section_separators = { left = "", right = "" }
    opts.extensions = vim.list_extend(opts.extensions or {}, {
      "lazy",
      "man",
      "nvim-dap-ui",
      "quickfix",
      "trouble",
    })
  end,
  config = function(_, opts)
    opts.extensions = LazyVim.dedup(opts.extensions)
    require("lualine").setup(opts)
  end,
}
