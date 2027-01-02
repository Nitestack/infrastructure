{
  homelab.apps.rdtclient = {
    expose = {
      mode = "public";
      host = "magnets";
    };

    services.web = {
      image = "rogerfar/rdtclient:2.0.150@sha256:a0414b95f95d23b10adb0db5898f80e2b4c7680ea08aa59978bacaf2b57f44c4";
      port = 6500;

      helpers.userIds = true;
      helpers.timezone = true;

      volumes = [
        {
          source = "db";
          target = "/data/db";
        }
        {
          source = "downloads";
          target = "/data/downloads";
        }
      ];
    };
  };
}
