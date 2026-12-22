-- ╭─────────────────────────────────────────────────────────╮
-- │ Nix                                                     │
-- ╰─────────────────────────────────────────────────────────╯

local flake = "(builtins.getFlake (toString ~/infrastructure))"

---@type LazySpec
return {
  {
    "nvim-treesitter/nvim-treesitter",
    opts = { ensure_installed = { "nix" } },
  },
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        nixd = {
          settings = {
            nixd = {
              nixpkgs = {
                expr = flake .. ".inputs.nixpkgs",
              },
              formatting = {
                command = { "nixfmt" },
              },
              options = {
                nixos = {
                  expr = flake .. ".nixosConfigurations.nixstation.options",
                },
                ["nix-wsl"] = {
                  expr = flake .. ".nixosConfigurations.wslstation.options",
                },
                ["home-manager"] = {
                  expr = flake .. ".nixosConfigurations.nixstation.options.home-manager.users.type.getSubOptions []",
                },
              },
            },
          },
          cmd = { "nixd", "--semantic-tokens=true" },
        },
      },
    },
  },
}
