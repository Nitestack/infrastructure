# Web console for systemd: unit status, live journal, and start/stop. It is the
# place to watch and trigger the backup units; see
# docs/homestation-backup-recovery.md. Cockpit must run natively: a container
# cannot see or control the host's systemd units.
#
# Like AdGuard Home, it is LAN-only behind Caddy at cockpit.<domain>. Port 9090
# is open to Docker bridges (Caddy) only, not to the LAN. Login uses the host's
# PAM accounts; starting units needs administrative access (sudo).
{
  config,
  ...
}:
let
  cfg = config.homelab;
  port = 9090;
  host = "cockpit.${cfg.domain}";
in
{
  homelab.caddy.extraHosts = ''
    @cockpit host ${host}
    handle @cockpit {
      reverse_proxy ${cfg.lanAddress}:${toString port}
    }
  '';

  services.cockpit = {
    enable = true;
    inherit port;
    openFirewall = false;
    # Cockpit rejects WebSocket connections from origins it does not know.
    allowed-origins = [ "https://${host}" ];
    # Caddy terminates TLS and forwards plain HTTP.
    settings.WebService = {
      AllowUnencrypted = true;
      ProtocolHeader = "X-Forwarded-Proto";
      ForwardedForHeader = "X-Forwarded-For";
    };
  };

  networking.firewall.extraInputRules = ''
    iifname "br-*" tcp dport ${toString port} accept
  '';
}
