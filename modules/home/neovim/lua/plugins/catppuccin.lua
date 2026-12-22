---@type LazyPluginSpec
return {
  "catppuccin/nvim",
  name = "catppuccin",
  ---@module "catppuccin"
  ---@type CatppuccinOptions
  opts = {
    flavour = dofile(vim.fn.stdpath("config") .. "/catppuccin-flavor.lua"),
    term_colors = true,
    float = { solid = true },
    styles = { loops = { "italic" } },
    lsp_styles = {
      virtual_text = {
        errors = { "bold" },
        hints = { "bold" },
        warnings = { "bold" },
        information = { "bold" },
      },
    },
    integrations = {
      blink_cmp = { style = "solid" },
    },
  },
}
