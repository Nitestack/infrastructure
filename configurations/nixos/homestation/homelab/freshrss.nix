{
  homelab.apps.freshrss = {
    expose = {
      mode = "public";
      host = "feed";
    };

    services.web = {
      image = "freshrss/freshrss:1.31.1@sha256:53369190b19f3df7a1eff4fbc950b32fb4adf38562869161ce4d6311c9d00c43";
      port = 80;

      helpers.timezone = true;

      environment = {
        CRON_MIN = "3,33";
      };

      volumes = [
        {
          source = "data";
          target = "/var/www/FreshRSS/data";
        }
        {
          source = "extensions";
          target = "/var/www/FreshRSS/extensions";
        }
      ];
    };
  };
}
