# ╭──────────────────────────────────────────────────────────╮
# │ Nh                                                       │
# ╰──────────────────────────────────────────────────────────╯
{
  lib,
  pkgs,
  ...
}:
let
  nh = lib.getExe pkgs.nh;
  nix-rebuild = pkgs.writeShellScriptBin "nix-rebuild" ''
    action="$1"
    shift

    if uname -r | grep -qEi 'microsoft'; then
      host="wslstation"
    else
      host="$(hostname)"
    fi

    exec ${nh} os "$action" -H "$host" -- "$@"
  '';

  mkRebuildAction =
    action:
    pkgs.writeShellScriptBin "nix-${action}" ''
      exec ${lib.getExe nix-rebuild} ${action} "$@"
    '';
in
{
  home.packages = map mkRebuildAction [
    "switch"
    "boot"
    "test"
  ];
}
