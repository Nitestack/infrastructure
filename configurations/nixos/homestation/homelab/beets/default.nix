{
  config,
  ...
}:
let
  cfg = config.homelab;
  username = config.meta.username;
  renderedConfigName = "beets-config.yaml";
  renderedConfigPath = config.sops.templates.${renderedConfigName}.path;
in
{
  homestation.renderedFiles.${renderedConfigName} = {
    source = ./config.yaml;
    replacements = {
      "@LASTFM_KEY@" = config.sops.placeholder."beets/lastfm-key";
    };
    owner = username;
    group = "users";
  };

  homelab.apps.beets.services.main = {
    image = "linuxserver/beets:2.15.0@sha256:83cc57e302570cfb5d4ec88172e9b1d92f8b4972ef22ed2ef3b1ba540e710363";

    volumes = [
      {
        source = "config";
        target = "/config";
        owner = username;
        group = "users";
      }
      {
        type = "library";
        library = "music";
        target = "/music";
      }
      {
        source = "${cfg.dataDir}/rdtclient/downloads";
        target = "/downloads";
      }
      {
        source = renderedConfigPath;
        target = "/config/config.yaml";
        readOnly = true;
      }
      {
        source = "${./classical.yaml}";
        target = "/config/classical.yaml";
        readOnly = true;
      }
    ];
  };
}
