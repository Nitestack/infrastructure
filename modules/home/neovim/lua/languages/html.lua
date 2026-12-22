-- ╭─────────────────────────────────────────────────────────╮
-- │ HTML                                                    │
-- ╰─────────────────────────────────────────────────────────╯

---@type LazySpec
return {
  {
    "nvim-treesitter/nvim-treesitter",
    opts = { ensure_installed = { "html" } },
  },
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        html = {},
        emmet_language_server = {},
      },
    },
  },
  {
    "stevearc/conform.nvim",
    opts = { formatters_by_ft = { html = { "prettierd" } } },
  },
}
