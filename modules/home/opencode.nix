# ╭──────────────────────────────────────────────────────────╮
# │ OpenCode                                                 │
# ╰──────────────────────────────────────────────────────────╯
{
  pkgs,
  osConfig,
  lib,
  ...
}:
let
  externalDirectories = [
    "/nix/store/*"
    "/tmp/*"
    "~/.cargo/*"
    "~/go/pkg/mod/*"
    "~/go/pkg/sumdb/*"
    "~/.local/share/pnpm/*"
    "~/.gradle/*"
    "~/.m2/repository/*"
  ];

  opencodeLauncher = pkgs.writeShellApplication {
    name = "opencode";
    text = ''
      NVIDIA_API_KEY="$(cat ${lib.escapeShellArg osConfig.sops.secrets.nim-api-key.path})"
      export NVIDIA_API_KEY
      exec ${lib.getExe pkgs.opencode} "$@"
    '';
  };
in
{
  programs.opencode = {
    enable = true;
    package = null;
    settings = {
      formatter = true;
      websearch.provider = "random";
      permissions = map (resource: {
        action = "external_directory";
        inherit resource;
        effect = "allow";
      }) externalDirectories;
      providers = {
        nvidia = { };
        openrouter = { };
      };
    };
    cli.theme.mode = if osConfig.meta.catppuccin.flavor == "latte" then "light" else "dark";
  };

  home.packages = [ opencodeLauncher ];
}
