{
  den.aspects.pluto.nixos = { config, pkgs, ... }: {

    sops = {
      secrets = {
        "host-heartbeat-url" = { };
      };
      templates."host-heartbeat.secrets" = {
        content = ''
          HOST_HRTBT_URL = ${config.sops.placeholder."host-heartbeat-url"}
        '';
      };
    };

    systemd.services.host-heartbeat = {
      description = "Host heartbeat to make a ping to a URL";
      after = [ "network-online.target" ];
      wants = [ "network-online.target" ];
      path = [ pkgs.curl ];
      serviceConfig = {
        Type = "oneshot";
        EnvironmentFile = config.sops.templates."host-heartbeat.secrets".path;
        DynamicUser = true;
        ProtectSystem = "strict";
        ProtectHome = true;
        PrivateTmp = true;
        NoNewPrivileges = true;
      };
      script = ''
        curl -fsS -m 10 --retry 3 -o /dev/null "$HOST_HRTBT_URL"
      '';
    };

    systemd.timers.host-heartbeat = {
      wantedBy = [ "timers.target" ];
      timerConfig = {
        OnCalendar = "*:0/5";
        AccuracySec = "10s";
      };
    };

  };
}
