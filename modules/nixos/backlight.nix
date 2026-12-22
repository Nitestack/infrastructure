# ╭──────────────────────────────────────────────────────────╮
# │ Backlight                                                │
# ╰──────────────────────────────────────────────────────────╯
{
  config,
  pkgs,
  lib,
  ...
}:
let
  backlightMonitors = lib.filter (monitor: monitor.backlight != null) config.meta.monitors;
  bash = lib.getExe pkgs.bash;
in
{
  boot.extraModulePackages = with config.boot.kernelPackages; [ ddcci-driver ];
  boot.kernelModules = [ "ddcci-backlight" ];

  # https://wiki.nixos.org/wiki/Backlight#External_Monitors
  services.udev.extraRules = lib.concatMapStringsSep "\n" (
    monitor:
    let
      inherit (monitor) backlight;
    in
    ''
      SUBSYSTEM=="i2c", ACTION=="add", ATTR{name}=="${backlight.busName}", TAG+="systemd", ENV{SYSTEMD_WANTS}+="ddcci-${backlight.i2cBus}.service"
    ''
  ) backlightMonitors;

  systemd.services = lib.listToAttrs (
    map (
      monitor:
      let
        inherit (monitor) backlight;
      in
      lib.nameValuePair "ddcci-${backlight.i2cBus}" {
        description = "Register DDC/CI backlight on ${backlight.i2cBus} (${monitor.name})";
        serviceConfig = {
          Type = "oneshot";
          ExecStartPre = "${pkgs.coreutils}/bin/sleep 30";
          ExecStart = ''${bash} -c 'printf "ddcci 0x37" > /sys/bus/i2c/devices/${backlight.i2cBus}/new_device' '';
        };
      }
    ) backlightMonitors
  );
}
