-- ╭─────────────────────────────────────────────────────────╮
-- │ Typst                                                   │
-- ╰─────────────────────────────────────────────────────────╯

---@type LazySpec
return {
  { import = "lazyvim.plugins.extras.lang.typst" },
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        tinymist = {
          offset_encoding = "utf-8",
          settings = {
            exportPdf = "onType",
          },
        },
      },
    },
  },
  {
    "stevearc/conform.nvim",
    opts = { formatters_by_ft = { bib = { "bibtex-tidy" } } },
  },
}
