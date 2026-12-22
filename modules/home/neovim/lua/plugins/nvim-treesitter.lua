---@type LazySpec
return {
  {
    "nvim-treesitter/nvim-treesitter",
    dependencies = {
      "andymass/vim-matchup",
      "RRethy/nvim-treesitter-endwise",
    },
    opts = {
      matchup = {
        enable = true,
        disable_virtual_text = true,
      },
      endwise = {
        enable = true,
      },
      ensure_installed = {
        "asm",
        "c",
        "diff",
        "query",
        "regex",
        "git_config",
        "git_rebase",
        "gitattributes",
        "gitcommit",
        "gitignore",
        "ssh_config",
        "ini",
        "xml",
        "desktop",
        "python",
        "toml",
      },
    },
  },
  { import = "lazyvim.plugins.extras.ui.treesitter-context" },
}
