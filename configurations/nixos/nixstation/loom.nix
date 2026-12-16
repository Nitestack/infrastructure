# ╭──────────────────────────────────────────────────────────╮
# │ Loom joined host                                         │
# ╰──────────────────────────────────────────────────────────╯
# loom-join: this host joins homestation's control and runs the gates of the runs placed here.
{ pkgs, ... }:
{
  services.loom.join = {
    enable = true;
    control = "https://192.168.178.20:7415";
    pin = "sha256:b92a61cf37c698df2e14903e3e98d9410be57541e915b46ecaf82713d496169a";
    worktreeRoot = "/home/nhan/loom-runs";
    runPort = 38270;
    devenv = pkgs.devenv;
  };
}
