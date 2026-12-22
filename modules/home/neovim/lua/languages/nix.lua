-- ╭─────────────────────────────────────────────────────────╮
-- │ Nix                                                     │
-- ╰─────────────────────────────────────────────────────────╯

local nix_flake_root = "~/infrastructure"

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
                expr = "(builtins.getFlake (toString " .. nix_flake_root .. ")).inputs.nixpkgs",
              },
              formatting = {
                command = { "nixfmt" },
              },
              options = {
                nixos = {
                  expr = "(builtins.getFlake (toString "
                    .. nix_flake_root
                    .. ")).nixosConfigurations.nixstation.options",
                },
                ["nix-wsl"] = {
                  expr = "(builtins.getFlake (toString "
                    .. nix_flake_root
                    .. ")).nixosConfigurations.wslstation.options",
                },
                ["home-manager"] = {
                  expr = "(builtins.getFlake (toString "
                    .. nix_flake_root
                    .. ")).nixosConfigurations.nixstation.options.home-manager.users.type.getSubOptions []",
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
