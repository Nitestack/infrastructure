---@type LazySpec
return {
  { import = "lazyvim.plugins.extras.util.mini-hipatterns" },
  {
    "nvim-mini/mini.hipatterns",
    opts = {
      tailwind = {
        enabled = false,
      },
    },
  },
  { import = "lazyvim.plugins.extras.editor.mini-files" },
  {
    "nvim-mini/mini.files",
    keys = {
      {
        "<leader>e",
        function()
          if not require("mini.files").close() then
            require("mini.files").open(vim.api.nvim_buf_get_name(0), true)
          end
        end,
        desc = "Open File Explorer (current dir)",
      },
      {
        "<leader>E",
        function()
          if not require("mini.files").close() then
            require("mini.files").open(vim.uv.cwd(), true)
          end
        end,
        desc = "Open File Explorer (cwd)",
      },
      { "<leader>fm", false },
      { "<leader>fM", false },
    },
  },
  { import = "lazyvim.plugins.extras.editor.mini-move" },
  {
    "nvim-mini/mini.move",
    keys = {
      { "<M-j>", "<Esc><cmd>m .+1<cr>==gi", mode = "i", desc = "Move down" },
      { "<M-k>", "<Esc><cmd>m .-2<cr>==gi", mode = "i", desc = "Move up" },
    },
  },
  { import = "lazyvim.plugins.extras.coding.mini-surround" },
}
