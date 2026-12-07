{
  config,
  pkgs,
  ...
}:
let
  username = config.meta.username;
  userUid = config.users.users.${username}.uid;
  userGid = config.ids.gids.users;
  effectiveUid = if userUid != null then toString userUid else "1000";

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
      enable = true;
      image = "deluan/navidrome:0.65.0@sha256:9e53a54af883627d7c4ca54a7a11c804e4b89844544eb715656fa93badce0ce4";
      port = 4533;
      runtime.user = "${effectiveUid}:${toString userGid}";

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
          type = "bind";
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
          type = "bind";
          source = "${navidromePlugins}";
          target = "/data/plugins";
          readOnly = true;
        }
      ];
    };
  };
}
