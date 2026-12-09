{
  homelab.apps.freshrss = {
    expose = {
      mode = "public";
      host = "feed";
    };

    services.web = {
      enable = true;
      image = "freshrss/freshrss:1.31.0@sha256:31b0acfcb8e11600aa6ce697ff8d9d7ea620c85d766e5e764f487b433d20d066";
      port = 80;

      helpers.timezone = true;

      environment = {
        CRON_MIN = "3,33";
      };

      volumes = [
        {
          type = "bind";
          source = "data";
          target = "/var/www/FreshRSS/data";
        }
        {
          type = "bind";
          source = "extensions";
          target = "/var/www/FreshRSS/extensions";
        }
      ];
    };
  };
}
