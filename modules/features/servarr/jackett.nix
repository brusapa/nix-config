{ den, ... }:
{
  den.aspects.jackett = {
    includes = [
      den.aspects.reverse-proxy
    ];

    nixos =
      { lib, config, ... }:
      let
        vars = {
          config-path = "/var/lib/jackett/.config";
          port = 9117;
        };
      in
      {

        users.groups.jackett.gid = config.ids.gids.jackett;
        users.users.jackett = {
          group = "jackett";
          home = vars.config-path;
          uid = config.ids.uids.jackett;
        };

        systemd.tmpfiles.rules = [
          "d ${vars.config-path} 0750 jackett jackett -"
        ];

        virtualisation.oci-containers.containers = {
          # Only Caddy on this host needs it
          servarr-vpn.ports = lib.mkAfter [
            "127.0.0.1:${toString vars.port}:${toString vars.port}/tcp"
          ];

          jackett = {
            # update-image: ^[0-9]+\.[0-9]+\.[0-9]+$
            image = "docker.io/linuxserver/jackett:0.25.109";

            volumes = [
              "${vars.config-path}:/config"
            ];

            environment = {
              TZ = "Europe/Madrid";
              PUID = toString config.users.users.jackett.uid;
              PGID = toString config.users.groups.jackett.gid;
            };

            dependsOn = [ "servarr-vpn" ];

            extraOptions = [
              "--network=container:servarr-vpn"
            ];
          };

          flaresolverr = {
            # update-image: ^v[0-9]+\.[0-9]+\.[0-9]+$
            image = "ghcr.io/flaresolverr/flaresolverr:v3.5.2";
            environment = {
              TZ = "Europe/Madrid";
            };

            dependsOn = [ "servarr-vpn" ];

            extraOptions = [
              "--network=container:servarr-vpn"
            ];
          };
        };

        reverseProxy.hosts.jackett.httpPort = vars.port;

      };
  };
}
