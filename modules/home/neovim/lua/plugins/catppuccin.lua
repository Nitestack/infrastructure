---@type LazyPluginSpec
return {
  "catppuccin/nvim",
  name = "catppuccin",
  ---@module "catppuccin"
  ---@type CatppuccinOptions
  opts = {
    flavour = dofile(vim.fn.stdpath("config") .. "/catppuccin-flavor.lua"),
    term_colors = true,
    float = {
      solid = true,
    },
    styles = {
      comments = { "italic" },
      conditionals = { "italic" },
      loops = { "italic" },
    },
    integrations = {
      blink_cmp = {
        style = "solid",
      },
      dap = true,
      dap_ui = true,
      flash = true,
      gitsigns = true,
      grug_far = true,
      lsp_trouble = true,
      markdown = true,
      mini = {
        enabled = true,
      },
      native_lsp = {
        enabled = true,
        virtual_text = {
          errors = { "bold" },
          hints = { "bold" },
          warnings = { "bold" },
          information = { "bold" },
        },
        underlines = {
          errors = { "undercurl" },
          hints = { "undercurl" },
          warnings = { "undercurl" },
          information = { "undercurl" },
        },
        inlay_hints = { background = true },
      },
      neotest = true,
      noice = true,
      render_markdown = true,
      semantic_tokens = true,
      snacks = {
        enabled = true,
      },
      treesitter = true,
      treesitter_context = true,
      which_key = true,
    },
  },
}
