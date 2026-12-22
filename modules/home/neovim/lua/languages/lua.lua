-- ╭─────────────────────────────────────────────────────────╮
-- │ Lua                                                     │
-- ╰─────────────────────────────────────────────────────────╯

---@type LazySpec
return {
  {
    "nvim-treesitter/nvim-treesitter",
    opts = { ensure_installed = { "lua", "luadoc", "luap" } },
  },
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        lua_ls = {
          settings = {
            Lua = {
              telemetry = {
                enable = false,
              },
              hover = { expandAlias = false },
              type = {
                castNumberToInteger = true,
              },
              hint = {
                paramName = "All",
                paramType = true,
                arrayIndex = "Disable",
                setType = true,
              },
              diagnostics = {
                unusedLocalExclude = { "_*" },
                disable = {
                  "inject-field",
                  "missing-fields",
                },
              },
            },
          },
        },
      },
    },
  },
  {
    "stevearc/conform.nvim",
    opts = { formatters_by_ft = { lua = { "stylua" } } },
  },
  {
    "mfussenegger/nvim-lint",
    opts = { linters_by_ft = { lua = { "selene" } } },
  },
  {
    "folke/lazydev.nvim",
    ---@module "lazydev"
    ---@param opts lazydev.Config
    opts = function(_, opts)
      opts.library = vim.list_extend(opts.library or {}, {
        { path = "lazy.nvim", words = { "LazySpec", "LazyPluginSpec" } },
      })
    end,
  },
}
