# ╭──────────────────────────────────────────────────────────╮
# │ NixOS WSL Home Manager Configuration                     │
# ╰──────────────────────────────────────────────────────────╯
{
  flake,
  lib,
  ...
}:
let
  inherit (flake.inputs) self;
in
{
  # ── Imports ───────────────────────────────────────────────────────────
  imports = [
    self.homeModules.base
    self.homeModules.interactive-only
  ];
  programs.git.signing = {
    format = lib.mkForce "ssh";
    key = lib.mkForce "~/.ssh/git_signing_ed25519.pub";
  };
}
