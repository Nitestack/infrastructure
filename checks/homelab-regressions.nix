{
  inputs,
  pkgs,
  system,
}:
let
  lib = inputs.nixpkgs.lib;

  baseModule = {
    fileSystems."/" = {
      device = "none";
      fsType = "tmpfs";
    };
    boot.loader.grub.devices = [ "/dev/null" ];
    virtualisation.docker.enable = true;
    virtualisation.oci-containers.backend = "docker";
    system.stateVersion = "26.05";
  };

  mkSystem =
    extraModules:
    lib.nixosSystem {
      inherit system;
      modules = [
        ../modules/nixos/homelab
        baseModule
      ]
      ++ extraModules;
    };

  failsEval =
    homelab:
    !(builtins.tryEval ((mkSystem [ { inherit homelab; } ]).config.system.build.toplevel.drvPath))
    .success;

  baseHomelab = {
    enable = true;
    domain = "example.test";
    lanAddress = "127.0.0.1";
  };

  goodConfig = mkSystem [
    {
      homelab = baseHomelab // {
        apps.demo.services.web = {
          image = "demo:latest";
        };
      };
    }
  ];

  caddyTransportConfig = mkSystem [
    (
      { config, ... }:
      {
        homelab = baseHomelab // {
          caddy.extraHosts =
            config.homelab.lib.mkProxyHost "extra" "extra.example.test" "127.0.0.1:9999"
              "header_up X-Test 1";
          cloudflared.tunnelId = "test-tunnel";
          apps = {
            demo = {
              expose = {
                mode = "public";
                host = "demo";
              };
              services.web = {
                image = "demo:latest";
                port = 443;
              };
            };
            demo_apex = {
              expose = {
                mode = "public";
                host = "@";
                targetService = "web";
              };
              services.web = {
                image = "demo:latest";
                port = 80;
              };
            };
            demo_private = {
              expose = {
                mode = "private";
                host = "private1";
                targetService = "web";
              };
              services.web = {
                image = "demo:latest";
                port = 8080;
              };
            };
            demo_host = {
              expose = {
                mode = "public";
                host = "hostapp";
              };
              services.web = {
                image = "demo:latest";
                port = 8123;
                privileges.networkMode = "host";
              };
            };
          };
        };
        services.adguardhome.enable = true;
      }
    )
  ];

  goodProject = goodConfig.config.homelab._composeProjects.demo;
  goodComposeService = goodProject.composeAttrs.services.web;
  goodNetworkService = goodConfig.config.systemd.services.container-edge-network or null;

  caddyContainer = caddyTransportConfig.config.virtualisation.oci-containers.containers."caddy";
  caddyfilePath = builtins.head (lib.splitString ":" (builtins.elemAt caddyContainer.volumes 0));
  forbiddenMount = builtins.elemAt caddyContainer.volumes 1;
  caddyGlobalConfig = caddyTransportConfig.config.homelab.caddy.globalConfig;
  caddyUnit = caddyTransportConfig.config.systemd.services.${caddyContainer.serviceName};
  composeUnit = caddyTransportConfig.config.systemd.services."homelab-demo";
  demoHostProject = caddyTransportConfig.config.homelab._composeProjects."demo-host";
  demoHostComposeService = demoHostProject.composeAttrs.services.web;
  cloudflaredIngress = caddyTransportConfig.config.services.cloudflared.tunnels."test-tunnel".ingress;
  firewallTCPPorts = caddyTransportConfig.config.networking.firewall.allowedTCPPorts;
  adguardRewrites = caddyTransportConfig.config.services.adguardhome.settings.filtering.rewrites;
in
assert goodComposeService.container_name == "demo";
assert goodComposeService.logging.driver == "journald";
assert !(goodComposeService ? healthcheck);
assert goodProject.composeAttrs.networks.default.name == "demo";
assert goodNetworkService != null;
assert lib.hasInfix "docker network create edge" goodNetworkService.script;
assert builtins.elem "container-edge-network.service" caddyUnit.requires;
assert builtins.elem "container-edge-network.service" composeUnit.requires;
assert failsEval (
  baseHomelab
  // {
    apps.demo.services.web = {
      image = "demo:latest";
      volumes = [
        {
          source = "../escape";
          target = "/data";
        }
      ];
    };
  }
);
assert failsEval {
  enable = true;
  lanAddress = "127.0.0.1";
};
assert failsEval {
  enable = true;
  domain = "example.test";
};
assert failsEval (baseHomelab // { logging.driver = "json-file"; });
assert failsEval (
  baseHomelab
  // {
    apps = {
      "foo_bar" = {
        expose = {
          mode = "private";
          host = "foo1";
          targetService = "web";
        };
        services.web = {
          image = "demo:latest";
          port = 80;
        };
      };
      "foo-bar" = {
        expose = {
          mode = "private";
          host = "foo2";
          targetService = "web";
        };
        services.web = {
          image = "demo:latest";
          port = 80;
        };
      };
    };
  }
);
assert failsEval (
  baseHomelab
  // {
    apps.demo = {
      expose = {
        mode = "private";
        host = "demo";
        targetService = "api_v1";
      };
      services = {
        "api_v1" = {
          image = "demo:latest";
          port = 80;
        };
        "api-v1" = {
          image = "demo:latest";
          port = 81;
        };
      };
    };
  }
);
assert failsEval (
  baseHomelab
  // {
    apps.demo.services.web = {
      image = "demo:latest";
      privileges.networkMode = "host";
      networks = [ "extra" ];
    };
  }
);
assert !(demoHostComposeService ? networks);
assert !(demoHostComposeService ? expose);
assert demoHostComposeService.network_mode == "host";
assert builtins.attrNames demoHostProject.composeAttrs.networks == [ "default" ];
assert lib.hasInfix "servers :8080" caddyGlobalConfig;
assert lib.hasInfix "trusted_proxies static private_ranges" caddyGlobalConfig;
assert cloudflaredIngress."*.example.test".service == "http://127.0.0.1:8080";
assert cloudflaredIngress."example.test".service == "http://127.0.0.1:8080";
assert cloudflaredIngress."*.example.test".originRequest.noTLSVerify == null;
assert cloudflaredIngress."*.example.test".originRequest.originServerName == null;
assert builtins.elem "127.0.0.1:8080:8080" caddyContainer.ports;
assert !builtins.elem 8080 firewallTCPPorts;
assert
  adguardRewrites == [
    {
      domain = "*.example.test";
      answer = "127.0.0.1";
      enabled = true;
    }
  ];
assert lib.hasSuffix ":/srv/errors:ro" forbiddenMount;
pkgs.runCommand "homelab-regressions" { } ''
  test -s ${goodProject.composeFile}
  grep -Fq 'reverse_proxy 127.0.0.1:8123' ${caddyfilePath}
  grep -Fq 'reverse_proxy 127.0.0.1:9999 {' ${caddyfilePath}
  ! grep -Eq 'reverse_proxy [^ ]+\{' ${caddyfilePath}
  grep -Fq 'servers :8080' ${caddyfilePath}
  grep -Fq 'trusted_proxies static private_ranges' ${caddyfilePath}
  grep -Fq 'error 403' ${caddyfilePath}
  touch "$out"
''
