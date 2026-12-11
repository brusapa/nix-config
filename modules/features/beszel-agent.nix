{
  den.aspects.beszelAgent = {
    nixos =
      {
        config,
        lib,
        pkgs,
        ...
      }:
      {

        sops = {
          secrets = {
            "beszel-agent/token" = { };
            "beszel-agent/key" = { };
          };
          templates."beszel-agent-secrets.env".content = ''
            KEY=${config.sops.placeholder."beszel-agent/key"}
            TOKEN=${config.sops.placeholder."beszel-agent/token"}
          '';
        };

        services.beszel.agent = {
          enable = true;
          smartmon.enable = true;
          environment = {
            DISABLE_SSH = "true";
            HUB_URL = "https://beszel.berango.brusapa.com";
          }
          # Rootful podman: the agent only finds the rootless socket by itself
          // lib.optionalAttrs config.virtualisation.podman.enable {
            DOCKER_HOST = "unix:///run/podman/podman.sock";
          };
          environmentFile = config.sops.templates."beszel-agent-secrets.env".path;
          extraPath = [ pkgs.intel-gpu-tools ];
        };

        # Add CAP_PERFMON capability to monitor GPUs
        systemd.services.beszel-agent.serviceConfig = {
          AmbientCapabilities = [ "CAP_PERFMON" ];
          CapabilityBoundingSet = [ "CAP_PERFMON" ];
          SystemCallFilter = [ "perf_event_open" ];
          # Access to the podman socket, for container metrics
          SupplementaryGroups = lib.optional config.virtualisation.podman.enable "podman";
        };
      };
  };
}
