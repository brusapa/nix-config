{ den, ... }:
{
  den.aspects.home-assistant = {
    includes = [
      den.aspects.reverse-proxy
    ];
    nixos =
      {
        lib,
        config,
        host,
        ...
      }:
      let
        inherit (lib) mkOption types;
        cfg = config.home-assistant;
      in
      {
        options.home-assistant = {
          subdomain = mkOption {
            type = types.str;
            default = "casa";
            example = "casa";
            description = "Subdomain for this Home Assistant instance";
          };

          backupPath = mkOption {
            type = types.nullOr types.path;
            default = null;
            description = "Host path for backups (null disables backups)";
          };

          openSonosFirewall = lib.mkEnableOption "Open the firewall port required by the Sonos integration";
        };

        config = {

          virtualisation.oci-containers.containers.home-assistant = {
            volumes = [
              "home-assistant-config:/config"
            ]
            ++ lib.optional (cfg.backupPath != null) "${toString cfg.backupPath}:/config/backups";

            environment.TZ = "Europe/Madrid";
            # update-image: ^[0-9]{4}\.[0-9]+\.[0-9]+$
            image = "ghcr.io/home-assistant/home-assistant:2026.12.3";

            extraOptions = [ "--network=host" ];

            capabilities = {
              NET_ADMIN = true;
              NET_RAW = true;
            };

          };

          reverseProxy.hosts.${cfg.subdomain}.httpPort = 8123;

          networking.firewall.interfaces.${host.wanInterface}.allowedTCPPorts =
            lib.mkIf cfg.openSonosFirewall
              [ 1400 ];
        };
      };
  };
}
