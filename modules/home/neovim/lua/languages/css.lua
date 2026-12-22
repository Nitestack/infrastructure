-- ╭─────────────────────────────────────────────────────────╮
-- │ CSS                                                     │
-- ╰─────────────────────────────────────────────────────────╯

---@type LazySpec
return {
  { import = "lazyvim.plugins.extras.lang.tailwind" },
  {
    "nvim-treesitter/nvim-treesitter",
    opts = { ensure_installed = { "css", "scss" } },
  },
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        cssls = {
          settings = {
            css = {
              lint = {
                unknownAtRules = "ignore",
              },
            },
          },
        },
        cssmodules_ls = {},
        tailwindcss = {
          autostart = false,
        },
      },
    },
  },
  {
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = {
        css = { "prettierd" },
        scss = { "prettierd" },
        sass = { "prettierd" },
      },
    },
  },
  {
    "luckasRanarison/tailwind-tools.nvim",
    name = "tailwind-tools",
    build = ":UpdateRemotePlugins",
    dependencies = "nvim-treesitter/nvim-treesitter",
    ft = {
      "javascript",
      "javascriptreact",
      "typescript",
      "typescriptreact",
      "css",
      "scss",
      "html",
    },
    ---@module "tailwind-tools"
    ---@type TailwindTools.Option
    opts = {
      server = {
        settings = {
          classAttributes = { "class", "class.*", ".*Class.*", ".*Class", ".*Style.*" },
          emmetCompletions = true,
          experimental = {
            classRegex = {
              { "clsx\\(([^)]*)\\)", "(?:'|\"|`)([^']*)(?:'|\"|`)" },
              "(?:enter|leave)(?:From|To)?=\\s*(?:\"|')([^(?:\"|')]*)",
              { "cva\\(([^)]*)\\)", "[\"'`]([^\"'`]*).*?[\"'`]" },
            },
          },
          lint = {
            cssConflict = "error",
          },
        },
      },
    },
  },
}
