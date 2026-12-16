# ╭──────────────────────────────────────────────────────────╮
# │ Loom control host                                        │
# ╰──────────────────────────────────────────────────────────╯
# loom-serve with its host listener for the LAN, loom-line with the engine on loopback, the
# daily encrypted backup, and the poll of main. Joined hosts reach the listener at 7415.
{
  services.loom = {
    control = {
      enable = true;
      minFreeGiB = 1;
      tokenFile = "/home/nhan/.config/loom/github-token";
      followRepo = "Nitestack/loom";
      hostListen = {
        address = "192.168.178.20";
        port = 7415;
        openFirewall = true;
        firewallInterface = "eno1";
      };
      line = {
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
}
