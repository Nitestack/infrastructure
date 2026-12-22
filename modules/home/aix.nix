{
  flake,
  lib,
  osConfig,
  ...
}:
let
  inherit (flake.inputs) aix;
  sopsPath = name: osConfig.sops.secrets.${name}.path;
  mkProfile = name: {
    label.file = sopsPath "aix/${name}-label";
    apiKey.file = sopsPath "aix/${name}";
  };
  gatewayProfiles = [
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
  ];
in
{
  imports = [ aix.homeManagerModules.aix ];

  programs.aix = {
    enable = true;
    endpoint.baseUrl.file = sopsPath "aix/base-url";
    profiles = lib.genAttrs gatewayProfiles mkProfile // {
      # Anthropic-only key; talks to Anthropic directly instead of the gateway.
      ae2 = mkProfile "ae2" // {
        baseUrl = "https://api.anthropic.com";
      };
    };
  };
}
