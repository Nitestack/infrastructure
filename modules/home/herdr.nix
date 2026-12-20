# ╭──────────────────────────────────────────────────────────╮
# │ Herdr                                                    │
# ╰──────────────────────────────────────────────────────────╯
{
  lib,
  pkgs,
  ...
}:
let
  # Start the herdr-core server from a login zsh so Home Manager session
  # variables (e.g. NH_FLAKE) are loaded once. Panes inherit that environment.
  herdrCoreStart = pkgs.writeShellScript "herdr-core-start" ''
    exec ${lib.getExe pkgs.zsh} -l -c 'exec ${lib.getExe' pkgs.herdr-core "hc"} server start'
  '';
in
{
  home.packages = with pkgs; [ herdr-core ];

  systemd.user.services.herdr-core = {
    Service = {
      Type = "oneshot";
      ExecStart = "${herdrCoreStart}";
    };

    Install.WantedBy = [ "default.target" ];
  };

  xdg.configFile."herdr-core/config.toml".source =
    (pkgs.formats.toml { }).generate "herdr-core-config.toml"
      {
        shell = [
          (lib.getExe pkgs.nushell)
        ];
      };
}
