{
  homelab.apps.rdtclient = {
    expose = {
      mode = "public";
      host = "magnets";
    };

    services.web = {
      image = "rogerfar/rdtclient:2.0.149@sha256:2036ec68198577a8e71e23efe62e31ebd9f511154e2702aa127a214e6022bdb5";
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
