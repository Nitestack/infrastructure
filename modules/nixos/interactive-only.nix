# ╭──────────────────────────────────────────────────────────╮
# │ Interactive Only Configuration                           │
# ╰──────────────────────────────────────────────────────────╯
{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    caddy
    python3

    ansible
    ffmpeg
    rclone
  ];

  programs.gnupg.agent.pinentryPackage = pkgs.pinentry-gnome3;
}
