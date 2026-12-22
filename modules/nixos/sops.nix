# ╭──────────────────────────────────────────────────────────╮
# │ NixOS Secrets (sops)                                     │
# ╰──────────────────────────────────────────────────────────╯
{
  config,
  flake,
  lib,
  ...
}:
let
  inherit (flake) inputs;
  inherit (inputs) self;
  inherit (config) meta;

  aixProfiles = [
    "p"
    "nim"
    "au"
    "adp"
    "ac"
    "acs"
    "nim1"
    "nim2"
    "nim3"
    "nim4"
    "nim5"
    "nim6"
    "ae2"
  ];
  aixSecretsFile = self + /secrets/shared/aix.yaml;
  mkAixSecret =
    name: key:
    lib.nameValuePair name {
      inherit key;
      sopsFile = aixSecretsFile;
      owner = meta.username;
    };
in
{
  imports = [
    inputs.sops-nix.nixosModules.sops
  ];

  sops = {
    age.sshKeyPaths = [ "/home/${meta.username}/.ssh/id_ed25519" ];

    secrets = {
      "nim-api-key" = {
        sopsFile = self + /secrets/shared/nim.yaml;
        owner = meta.username;
      };
    }
    // builtins.listToAttrs (
      (map (profile: mkAixSecret "aix/${profile}" "aix/${profile}/key") aixProfiles)
      ++ (map (profile: mkAixSecret "aix/${profile}-label" "aix/${profile}/label") aixProfiles)
      ++ [ (mkAixSecret "aix/base-url" "aix/base_url") ]
    );
  };
}
