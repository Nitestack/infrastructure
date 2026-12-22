---@type LazyPluginSpec
return {
  "nvim-lualine/lualine.nvim",
  opts = function(_, opts)
    opts.options = opts.options or {}
    opts.options.theme = "catppuccin-nvim"
    opts.options.component_separators = { left = "", right = "" }
    opts.options.section_separators = { left = "", right = "" }
    opts.extensions = LazyVim.dedup(vim.list_extend(opts.extensions or {}, {
      "man",
      "quickfix",
      "trouble",
    }))
  end,
}
