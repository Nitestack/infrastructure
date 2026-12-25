{ config, ... }:
let
  dbEnv = {
    POSTGRES_USER = "audiomuse";
    POSTGRES_DB = "audiomusedb";
  };

  mkAudiomuse =
    serviceType: suffix: extra:
    {
      image = "ghcr.io/neptunehub/audiomuse-ai:3.8.4@sha256:567ee9eef893c5fe1a3b9a56de1de117d7b50a4c767f55448d609cbfacaac2e4";
      helpers.timezone = true;
      environmentFiles = [ config.sops.templates."audiomuse-ai.env".path ];
      environment = dbEnv // {
        SERVICE_TYPE = serviceType;
        POSTGRES_HOST = "postgres";
        POSTGRES_PORT = "5432";
        TEMP_DIR = "/app/temp_audio";
      };
      volumes = [
        {
          type = "volume";
          volume = "temp-audio-${suffix}";
          target = "/app/temp_audio";
        }
        {
          type = "volume";
          volume = "plugins-${suffix}";
          target = "/app/plugin/installed";
        }
      ];
      dependsOn.postgres = { };
    }
    // extra;
in
{
  homelab.apps.audiomuse-ai = {
    expose = {
      mode = "private";
      host = "muse";
      targetService = "audiomuse-ai-flask";
    };

    services.postgres = {
      image = "postgres:15-alpine";
      containerName = "audiomuse-postgres";
      helpers.timezone = true;
      environmentFiles = [ config.sops.templates."audiomuse-ai.env".path ];
      environment = dbEnv;
      volumes = [
        {
          source = "db";
          target = "/var/lib/postgresql/data";
        }
      ];
    };

    services.audiomuse-ai-flask = mkAudiomuse "flask" "flask" {
      containerName = "audiomuse-ai-flask-app";
      port = 8000;
    };

    services.audiomuse-ai-worker = mkAudiomuse "worker" "worker" {
      containerName = "audiomuse-ai-worker-instance";
    };
  };
}
