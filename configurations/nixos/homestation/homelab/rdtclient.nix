{
  ...
}:
{
  homelab.apps.rdtclient = {
    expose = {
      mode = "public";
      host = "magnets";
    };

    services.web = {
      enable = true;
      image = "rogerfar/rdtclient:2.0.144@sha256:412d4bce6a92fbb1ece5696460b333bdb8e4adb4f25744dc4aedea9d5d24ef9d";
      port = 6500;

      helpers.userIds = true;
      helpers.timezone = true;

      volumes = [
        {
          type = "bind";
          source = "db";
          target = "/data/db";
        }
        {
          type = "bind";
          source = "downloads";
          target = "/data/downloads";
        }
      ];
    };
  };
}
