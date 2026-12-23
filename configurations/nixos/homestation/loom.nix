# ╭──────────────────────────────────────────────────────────╮
# │ Loom                                                     │
# ╰──────────────────────────────────────────────────────────╯
{
  config,
  pkgs,
  ...
}:
let
  cfg = config.homelab;
  host = "loom.${cfg.domain}";
  remotePort = 7413;
in
{
  homelab.caddy.extraHosts =
    cfg.lib.mkProxyHost "loom" host "${cfg.lanAddress}:${toString remotePort}"
      "header_up X-Forwarded-Host {host}";

  services.loom = {
    control = {
      enable = true;
      followRepo = "Nitestack/loom";
      hostListen = {
        address = cfg.lanAddress;
        port = 7415;
        openFirewall = true;
        firewallInterface = "eno1";
      };
      remote = {
        listen = {
          address = cfg.lanAddress;
          port = remotePort;
        };
        trustedProxy = "172.22.0.2";
        publicUrl = "https://${host}";
        oidcIssuer = "https://id.${cfg.domain}";
        oidcClientId = "f8eef5c4-04c3-45d7-a4de-fe23896c52f3";
      };
      line = {
        devenv = pkgs.devenv;
        safe = false;
        repos = [ "Nitestack/loom" ];
        runPort = 38260;
        temporalAddress = "127.0.0.1:38233";
      };
    };
    backup = {
      enable = true;
      target = "/home/nhan/.local/share/loom-backups";
      passphraseFile = "/home/nhan/.config/loom/backup-passphrase";
    };
  };

  networking.firewall.extraInputRules = cfg.lib.allowDockerBridgePort remotePort;
}
