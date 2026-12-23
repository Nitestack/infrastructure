{
  config,
  pkgs,
  ...
}:
let
  cfg = config.homelab;
  username = config.meta.username;

  audiomusePlugin = pkgs.fetchurl {
    url = "https://github.com/NeptuneHub/AudioMuse-AI-NV-plugin/releases/download/v11/audiomuseai.ndp";
    hash = "sha256-O+k+6/5XPxlaNpbF5PQRok/iKuR5mbQSSf88vsmxm6A=";
  };
  navidromePlugins = pkgs.runCommand "navidrome-plugins" { } ''
    mkdir -p "$out"
    install -m 0444 \
      ${audiomusePlugin} \
      "$out/audiomuseai.ndp"
  '';
in
{
  homelab.apps.navidrome = {
    expose = {
      mode = "public";
      host = "music";
    };

    services.web = {
      image = "deluan/navidrome:0.66.0@sha256:3df0fca81d2b81d3ccff31ab654dff091f87925aaf88ff1724fc4a6baed2e04f";
      port = 4533;
      runtime.user = "${cfg.lib.userUid}:${cfg.lib.userGid}";

      environment = {
        ND_DEEZER_LANGUAGE = "en,de";
        ND_LASTFM_LANGUAGE = "en,de";
        ND_ENABLEINSIGHTSCOLLECTOR = "false";
        ND_SCANNER_PURGEMISSING = "always";
        ND_MUSICFOLDER = "/music/mainstream";
        ND_DEFAULTTHEME = "Spotify-ish";
        ND_ENABLESHARING = "true";
        ND_ENABLESTARRATING = "false";
        ND_PLUGINS_ENABLED = "true";
        ND_AGENTS = "audiomuseai,deezer,lastfm,listenbrainz";
      };

      environmentFiles = [ config.sops.templates."navidrome.env".path ];

      volumes = [
        {
          source = "data";
          target = "/data";
          owner = username;
          group = "users";
        }
        {
          type = "library";
          library = "music";
          target = "/music";
          readOnly = true;
        }
        {
          source = "${navidromePlugins}";
          target = "/data/plugins";
          readOnly = true;
        }
      ];
    };
  };
}
