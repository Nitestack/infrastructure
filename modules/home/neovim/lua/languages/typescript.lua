-- ╭─────────────────────────────────────────────────────────╮
-- │ TypeScript                                              │
-- ╰─────────────────────────────────────────────────────────╯

---@type _.lspconfig.settings.vtsls.Typescript
local tsserver_settings = {
  locale = "en",
  format = {
    insertSpaceAfterFunctionKeywordForAnonymousFunctions = false,
    insertSpaceAfterTypeAssertion = true,
    semicolons = "insert",
    indentSize = vim.opt.shiftwidth,
    convertTabsToSpaces = vim.opt.expandtab,
    tabSize = vim.opt.tabstop,
  },
  preferences = {
    quoteStyle = "double",
    importModuleSpecifier = "non-relative",
  },
  suggest = {
    completeFunctionCalls = true,
    jsdoc = {
      generateReturns = false,
    },
  },
  inlayHints = {
    parameterNames = { enabled = "literals" },
    functionParameterTypes = { enabled = true },
    variableTypes = { enabled = true },
    propertyDeclarationTypes = { enabled = true },
    enumMemberValues = { enabled = true },
  },
  updateImportsOnFileMove = { enabled = "always" },
}

local function pkg_key(lhs, method, desc, args)
  return {
    lhs,
    function()
      require("package-info")[method](args)
    end,
    desc = desc,
  }
end

---@type LazySpec
return {
  { import = "lazyvim.plugins.extras.lang.typescript" },
  { import = "lazyvim.plugins.extras.lang.prisma" },
  { import = "lazyvim.plugins.extras.linting.eslint" },
  {
    "nvim-treesitter/nvim-treesitter",
    opts = function(_, opts)
      opts.ensure_installed = vim.list_extend(opts.ensure_installed or {}, {
        "angular",
        "astro",
        "javascript",
        "jsdoc",
      })
      vim.api.nvim_create_autocmd({ "BufReadPost", "BufNewFile" }, {
        pattern = { "*.component.html", "*.container.html" },
        callback = function()
          vim.treesitter.start(nil, "angular")
        end,
      })
    end,
  },
  {
    "neovim/nvim-lspconfig",
    opts = function(_, opts)
      opts.servers.angularls = opts.servers.angularls or {}
      opts.servers.astro = opts.servers.astro or {}
      opts.servers.vtsls = vim.tbl_deep_extend("force", opts.servers.vtsls or {}, {
        settings = {
          typescript = tsserver_settings,
          javascript = tsserver_settings,
          vtsls = {
            enableMoveToFileCodeAction = true,
          },
        },
      })
      LazyVim.extend(opts.servers.vtsls, "settings.vtsls.tsserver.globalPlugins", {
        {
          name = "@angular/language-server",
          enableForWorkspaceTypeScriptVersions = true,
        },
        {
          name = "@astrojs/ts-plugin",
          enableForWorkspaceTypeScriptVersions = true,
        },
      })
      opts.setup = opts.setup or {}
      opts.setup.angularls = function()
        Snacks.util.lsp.on({ name = "angularls" }, function(_, client)
          -- HACK: disable angular renaming capability due to duplicate rename popping up
          client.server_capabilities.renameProvider = false
        end)
      end
    end,
  },
  {
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = {
        javascript = { "prettierd" },
        javascriptreact = { "prettierd" },
        typescript = { "prettierd" },
        typescriptreact = { "prettierd" },
        htmlangular = { "prettierd" },
        astro = { "prettierd" },
      },
    },
  },
  {
    "mfussenegger/nvim-lint",
    opts = {
      linters_by_ft = {
        javascript = { "eslint_d" },
        javascriptreact = { "eslint_d" },
        typescript = { "eslint_d" },
        typescriptreact = { "eslint_d" },
      },
    },
  },
  {
    "vuki656/package-info.nvim",
    dependencies = { "MunifTanjim/nui.nvim" },
    event = { "BufReadPre package.json", "BufNewFile package.json" },
    keys = {
      pkg_key("<leader>ns", "show", "Show latest package version", { force = true }),
      pkg_key("<leader>nh", "hide", "Hide package versions"),
      pkg_key("<leader>nt", "toggle", "Toggle package versions"),
      pkg_key("<leader>nu", "update", "Update dependency"),
      pkg_key("<leader>nd", "delete", "Delete dependency"),
      pkg_key("<leader>ni", "install", "Install dependency"),
      pkg_key("<leader>nv", "change_version", "Change dependency version"),
    },
    opts = {
      package_manager = "pnpm",
    },
  },
  {
    "folke/which-key.nvim",
    opts = {
      spec = {
        { "<leader>n", group = "node.js" },
      },
    },
  },
}
