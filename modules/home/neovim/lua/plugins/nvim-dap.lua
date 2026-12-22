---@type LazySpec
return {
  { import = "lazyvim.plugins.extras.dap.core" },
  {
    "mfussenegger/nvim-dap",
    ft = { "dap-repl", "dapui_watches", "dapui_hover" },
    keys = {
      {
        "<leader>dc",
        function()
          require("dap").continue()
        end,
        desc = "Continue",
      },
      {
        "<F5>",
        function()
          require("dap").continue()
        end,
        desc = "Continue",
      },
      {
        "<leader>dt",
        function()
          require("dap").terminate()
        end,
        desc = "Terminate",
      },
      {
        "<F17>", -- Shift+F5
        function()
          require("dap").terminate()
        end,
        desc = "Terminate",
      },
      {
        "<leader>dr",
        function()
          require("dap").restart_frame()
        end,
        desc = "Restart",
      },
      {
        "<F29>", -- Ctrl+F5
        function()
          require("dap").restart_frame()
        end,
        desc = "Restart",
      },
      {
        "<leader>dp",
        function()
          require("dap").pause()
        end,
        desc = "Pause",
      },
      {
        "<F6>",
        function()
          require("dap").pause()
        end,
        desc = "Pause",
      },
      {
        "<leader>da",
        function()
          require("dap").continue({
            before = function(config)
              local args = type(config.args) == "function" and (config.args() or {}) or config.args or {}
              config = vim.deepcopy(config)
              ---@cast args string[]
              config.args = function()
                local new_args = vim.fn.input("Run with args: ", table.concat(args, " ")) --[[@as string]]
                return vim.split(vim.fn.expand(new_args) --[[@as string]], " ")
              end
              return config
            end,
          })
        end,
        desc = "Run with Args",
      },
      {
        "<leader>db",
        function()
          require("dap").toggle_breakpoint()
        end,
        desc = "Toggle Breakpoint",
      },
      {
        "<F9>",
        function()
          require("dap").toggle_breakpoint()
        end,
        desc = "Toggle Breakpoint",
      },
      {
        "<leader>dB",
        function()
          require("dap").clear_breakpoints()
        end,
        desc = "Clear Breakpoints",
      },
      {
        "<leader>dC",
        function()
          require("dap").set_breakpoint(vim.fn.input("Breakpoint condition: "))
        end,
        desc = "Set Breakpoint Condition",
      },
      {
        "<F21>", -- Shift+F9
        function()
          require("dap").set_breakpoint(vim.fn.input("Breakpoint condition: "))
        end,
        desc = "Set Breakpoint Condition",
      },
      {
        "<leader>dO",
        function()
          require("dap").step_over()
        end,
        desc = "Step Over",
      },
      {
        "<F10>",
        function()
          require("dap").step_over()
        end,
        desc = "Step Over",
      },
      {
        "<leader>di",
        function()
          require("dap").step_into()
        end,
        desc = "Step Into",
      },
      {
        "<F11>",
        function()
          require("dap").step_into()
        end,
        desc = "Step Into",
      },
      {
        "<leader>do",
        function()
          require("dap").step_out()
        end,
        desc = "Step Out",
      },
      {
        "<F23>", -- Shift+F11
        function()
          require("dap").step_out()
        end,
        desc = "Step Out",
      },
      {
        "<leader>dq",
        function()
          require("dap").close()
        end,
        desc = "Close",
      },
      {
        "<leader>ds",
        function()
          require("dap").run_to_cursor()
        end,
        desc = "Run to Cursor",
      },
      {
        "<leader>dR",
        function()
          require("dap").repl.toggle()
        end,
        desc = "Toggle REPL",
      },
    },
  },
  {
    "nvim-treesitter/nvim-treesitter",
    dependencies = {
      "LiadOz/nvim-dap-repl-highlights",
      ft = "dap-repl",
      opts = {},
    },
    opts = function(_, opts)
      opts.ensure_installed = vim.list_extend(opts.ensure_installed or {}, { "dap_repl" })
    end,
  },
  {
    "theHamsta/nvim-dap-virtual-text",
    cmd = {
      "DapVirtualTextEnable",
      "DapVirtualTextDisable",
      "DapVirtualTextToggle",
      "DapVirtualTextForceRefresh",
    },
    ---@module "nvim-dap-virtual-text"
    ---@type nvim_dap_virtual_text_options
    opts = {
      commented = true,
    },
  },
}
