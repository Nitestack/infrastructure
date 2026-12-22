---@type LazySpec
return {
  {
    "Nitestack/comment-box.nvim",
    dependencies = "folke/ts-comments.nvim",
    keys = {
      {
        "<leader>hb",
        function()
          require("comment-box").llbox()
        end,
        mode = { "n", "v" },
        desc = "Box Title",
      },
      {
        "<leader>ht",
        function()
          require("comment-box").llline()
        end,
        mode = { "n", "v" },
        desc = "Titled Line",
      },
      {
        "<leader>hd",
        function()
          require("comment-box").dbox()
        end,
        mode = { "n", "v" },
        desc = "Remove a box",
      },
      {
        "<leader>hl",
        function()
          require("comment-box").line()
        end,
        mode = "n",
        desc = "Simple Line",
      },
    },
    opts = {},
  },
  {
    "folke/which-key.nvim",
    opts = {
      spec = {
        { "<leader>h", group = "headers", mode = { "n", "v" } },
      },
    },
  },
}
