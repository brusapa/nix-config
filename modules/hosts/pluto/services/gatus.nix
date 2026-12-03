{ den, ... }:
{
  den.aspects.pluto = {
    includes = [
      den.aspects.reverse-proxy
    ];
    nixos =
      { config, ... }:
      {
        # Import the needed secrets
        sops = {
          secrets = {
            "ntfy/gatus-token" = { };
          };
          templates."gatus-secrets.env" = {
            content = ''
              NTFY_TOKEN=${config.sops.placeholder."ntfy/gatus-token"}
            '';
          };
        };

        services.gatus = {
          enable = true;
          environmentFile = config.sops.templates."gatus-secrets.env".path;
          settings = {
            web.port = 16723;
            endpoints = [
              {
                name = "Home Assistant berango";
                url = "https://casa.berango.brusapa.com";
                interval = "1m";
                conditions = [
                  "[STATUS] == 200"
                  "[RESPONSE_TIME] < 2000"
                ];
                alerts = [
                  {
                    type = "ntfy";
                  }
                ];
              }
              {
                name = "Home Assistant sonabia";
                url = "https://casa.sonabia.brusapa.com";
                interval = "1m";
                conditions = [
                  "[STATUS] == 200"
                  "[RESPONSE_TIME] < 2000"
                ];
                alerts = [
                  {
                    type = "ntfy";
                  }
                ];
              }
              {
                name = "Immich";
                url = "https://fotos.berango.brusapa.com/api/server/ping";
                interval = "1m";
                conditions = [
                  "[STATUS] == 200"
                  "[BODY].res == pong"
                  "[RESPONSE_TIME] < 2000"
                ];
                alerts = [
                  {
                    type = "ntfy";
                  }
                ];
              }
              {
                name = "Jellyfin";
                url = "https://jellyfin.berango.brusapa.com/health";
                interval = "1m";
                conditions = [
                  "[STATUS] == 200"
                  "[BODY] == Healthy"
                  "[RESPONSE_TIME] < 2000"
                ];
                alerts = [
                  {
                    type = "ntfy";
                  }
                ];
              }
            ];
            alerting = {
              email = {
                from = "gatus@brusapa.com";
                host = "127.0.0.1";
                port = 25;
                to = "brusapa@brusapa.com";
              };
              ntfy = {
                topic = "solarsystemstatus";
                url = "https://ntfy.pluto.brusapa.com";
                token = "\${NTFY_TOKEN}";
                email = "brusapa@brusapa.com";
                default-alert = {
                  description = "health check fallido";
                  send-on-resolved = true;
                  failure-threshold = 1;
                  success-threshold = 1;
                };
              };
            };
          };
        };

        reverseProxy.hosts.gatus.httpPort = config.services.gatus.settings.web.port;
      };
  };
}
