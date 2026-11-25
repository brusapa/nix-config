{ den, ... }:
{
  den.aspects.healthchecks = {
    includes = [
      den.aspects.reverse-proxy
    ];
    nixos =
      { config, pkgs, ... }:
      let
        port = 12137;
      in
      {
        # Import the needed secrets
        sops = {
          secrets = {
            "healthchecks/secret-key" = {
              owner = config.services.healthchecks.user;
            };
            "ntfy/healthchecks-token" = {
              owner = config.services.healthchecks.user;
            };
            "healthchecks/heartbeat-url" = { };
          };
          templates."healthchecks-heartbeat.secrets" = {
            content = ''
              HC_HRTBT_URL = ${config.sops.placeholder."healthchecks/heartbeat-url"}
            '';
          };
        };

        services.healthchecks = {
          enable = true;
          port = port;
          settings = {
            ADMINS = "brusapa@brusapa.com";
            SECRET_KEY_FILE = config.sops.secrets."healthchecks/secret-key".path;
            NTFY_SH_TOKEN_FILE = config.sops.secrets."ntfy/healthchecks-token".path;
            DEFAULT_FROM_EMAIL = "healthchecks@brusapa.com";
            EMAIL_HOST = "127.0.0.1";
            EMAIL_PORT = "25";
            EMAIL_USE_TLS = "False";
          };
        };

        systemd.services.healthchecks-heartbeat = {
          description = "Heartbeat to a healthchecks instance";
          after = [ "network-online.target" ];
          wants = [ "network-online.target" ];
          path = [
            pkgs.curl
            pkgs.systemd
          ];
          serviceConfig = {
            Type = "oneshot";
            EnvironmentFile = config.sops.templates."healthchecks-heartbeat.secrets".path;
            DynamicUser = true;
            ProtectSystem = "strict";
            ProtectHome = true;
            PrivateTmp = true;
            NoNewPrivileges = true;
          };
          script = ''
            if systemctl is-active --quiet healthchecks-sendalerts \
               && curl -fsS -m 10 -o /dev/null https://healthchecks.${config.reverseProxy.baseDomain}/api/v3/status/; then
              curl -fsS -m 10 --retry 3 -o /dev/null "$HC_HRTBT_URL"
            else
              curl -fsS -m 10 --retry 3 -o /dev/null "$HC_HRTBT_URL/fail"
              exit 1
            fi
          '';
        };

        systemd.timers.healthchecks-heartbeat = {
          wantedBy = [ "timers.target" ];
          timerConfig = {
            OnCalendar = "*:0/5";
            AccuracySec = "10s";
          };
        };

        reverseProxy.hosts.healthchecks.httpPort = port;
      };
  };
}
