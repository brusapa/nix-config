{ den, ... }:
{
  den.aspects.ntfy = {
    includes = [
      den.aspects.reverse-proxy
    ];
    nixos =
      { config, pkgs, ... }:
      let
        port = 34521;
      in
      {
        # Import the needed secrets
        sops = {
          secrets = {
            "ntfy/bruno-password" = { };
            "ntfy/sun-password" = { };
            "ntfy/pluto-password" = { };
            "ntfy/beszel-token" = { };
            "ntfy/healthchecks-token" = { };
            "ntfy/gatus-token" = { };
            "ntfy/hrtbt-canary-token" = { };
            "ntfy/hrtbt-canary-url" = { };
            "ntfy/web-push-public-key" = { };
            "ntfy/web-push-private-key" = { };
          };
          templates = {
            "ntfy-secrets.env".content = ''
              NTFY_AUTH_USERS='bruno:${config.sops.placeholder."ntfy/bruno-password"}:admin,sun:${
                config.sops.placeholder."ntfy/sun-password"
              }:user,pluto:${config.sops.placeholder."ntfy/pluto-password"}:user'
              NTFY_AUTH_TOKENS='pluto:${config.sops.placeholder."ntfy/beszel-token"}:beszel,pluto:${
                config.sops.placeholder."ntfy/healthchecks-token"
              }:healthchecks,pluto:${config.sops.placeholder."ntfy/hrtbt-canary-token"}:hrtbt-canary,pluto:${
                config.sops.placeholder."ntfy/gatus-token"
              }:gatus'
              NTFY_WEB_PUSH_PUBLIC_KEY=${config.sops.placeholder."ntfy/web-push-public-key"}
              NTFY_WEB_PUSH_PRIVATE_KEY=${config.sops.placeholder."ntfy/web-push-private-key"}
            '';
            "ntfy-heartbeat-secrets.env".content = ''
              HC_HRTBT_URL=${config.sops.placeholder."ntfy/hrtbt-canary-url"}
              NTFY_TOKEN=${config.sops.placeholder."ntfy/hrtbt-canary-token"}
            '';
          };
        };

        services.ntfy-sh = {
          enable = true;
          environmentFile = config.sops.templates."ntfy-secrets.env".path;
          settings = {
            listen-http = ":${toString port}";

            # Proxy options
            behind-proxy = true;
            base-url = "https://ntfy.external.brusapa.com";

            # Mail options
            smtp-sender-addr = "127.0.0.1:25";
            smtp-sender-from = "ntfy@$brusapa.com";
            # Incoming email
            #smtp-server-listen = ":2525";
            #smtp-server-domain = "example.com";

            # Auth options
            auth-default-access = "deny-all";
            auth-access = [
              "sun:solarsystemstatus:write-only"
              "pluto:solarsystemstatus:write-only"
              "pluto:hrtbt-canary:read-write"
            ];
            enable-login = true;
            require-login = true;

            # Web push
            web-push-file = "/var/lib/ntfy-sh/webpush.db";
            web-push-email-address = "brusapa@brusapa.com";
          };
        };

        reverseProxy.hosts.ntfy.httpPort = port;

        # Service heartbeat
        systemd.services.ntfy-heartbeat = {
          after = [ "network-online.target" ];
          wants = [ "network-online.target" ];
          path = [
            pkgs.curl
            pkgs.systemd
            pkgs.gnugrep
            pkgs.coreutils
          ];
          serviceConfig = {
            Type = "oneshot";
            EnvironmentFile = config.sops.templates."ntfy-heartbeat-secrets.env".path;
            DynamicUser = true;
            ProtectSystem = "strict";
            ProtectHome = true;
            NoNewPrivileges = true;
          };
          script = ''
            BASE=${config.services.ntfy-sh.settings.base-url}
            TOPIC=hrtbt-canary
            MSG="hb-$(date +%s)-$RANDOM"
            AUTH=(-H "Authorization: Bearer $NTFY_TOKEN")

            if systemctl is-active --quiet ntfy-sh \
               && curl -fsS -m 10 -o /dev/null "''${AUTH[@]}" -d "$MSG" "$BASE/$TOPIC" \
               && curl -fsS -m 10 "''${AUTH[@]}" "$BASE/$TOPIC/json?poll=1&since=2m" | grep -qF "$MSG"; then
              curl -fsS -m 10 --retry 3 -o /dev/null "$HC_HRTBT_URL"
            else
              curl -fsS -m 10 --retry 3 -o /dev/null "$HC_HRTBT_URL/fail"
              exit 1
            fi
          '';
        };

        systemd.timers.ntfy-heartbeat = {
          wantedBy = [ "timers.target" ];
          timerConfig = {
            OnCalendar = "*:0/5";
            AccuracySec = "10s";
          };
        };
      };
  };
}
