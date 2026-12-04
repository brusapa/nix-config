{ den, ... }:
{
  # qBittorrent in the network namespace of the VPN container. Paths come from
  # the servarr options.
  den.aspects.qbittorrent = {
    includes = [
      den.aspects.reverse-proxy
    ];

    nixos =
      { lib, config, ... }:
      let
        cfg = config.servarr;
        service-name = "qbittorrent";
        config-path = "/var/lib/${service-name}";
        webui-port = 18080;
        hasIncomplete = cfg.incompleteDir != null;
      in
      {
        users.users.${service-name} = {
          group = "media";
          isSystemUser = true;
          # Fixed: it owns every downloaded file
          uid = 976;
        };

        systemd.tmpfiles.rules = [
          "d ${config-path} 0750 ${service-name} media -"
          "d ${cfg.downloadsDir} 0755 ${service-name} media"
        ]
        ++ lib.optional hasIncomplete "d ${cfg.incompleteDir} 0755 ${service-name} media";

        virtualisation.oci-containers.containers = {
          servarr-vpn = {
            # Only Caddy on this host needs the web UI
            ports = lib.mkAfter [ "127.0.0.1:${toString webui-port}:${toString webui-port}/tcp" ];
            environment = {
              VPN_PORT_FORWARDING_UP_COMMAND = ''
                /bin/sh -c 'wget -O- -nv --retry-connrefused --post-data "json={\"listen_port\":{{PORT}},\"current_network_interface\":\"{{VPN_INTERFACE}}\",\"random_port\":false,\"upnp\":false}" http://127.0.0.1:${toString webui-port}/api/v2/app/setPreferences'
              '';
              VPN_PORT_FORWARDING_DOWN_COMMAND = ''
                /bin/sh -c 'wget -O- -nv --retry-connrefused --post-data "json={\"listen_port\":0,\"current_network_interface\":\"lo\"}" http://127.0.0.1:${toString webui-port}/api/v2/app/setPreferences'
              '';
            };
          };

          ${service-name} = {
            # Single-digit major only: the repository also has unrelated tags like 20.04.1
            # update-image: ^[0-9]\.[0-9]+\.[0-9]+$
            image = "lscr.io/linuxserver/qbittorrent:5.3.1";

            volumes = [
              "${config-path}:/config"
              "${cfg.downloadsDir}:/downloads"
            ]
            ++ lib.optional hasIncomplete "${cfg.incompleteDir}:/incoming";

            environment = {
              TZ = "Europe/Madrid";
              PUID = toString config.users.users.${service-name}.uid;
              PGID = toString config.users.groups.media.gid;
              WEBUI_PORT = "${toString webui-port}";
            };

            dependsOn = [ "servarr-vpn" ];

            extraOptions = [
              "--network=container:servarr-vpn"
            ];
          };
        };

        # Don't download to the root filesystem if a download disk isn't mounted
        systemd.services."${config.virtualisation.oci-containers.backend}-${service-name}".unitConfig.RequiresMountsFor =
        [
          cfg.downloadsDir
        ]
        ++ lib.optional hasIncomplete cfg.incompleteDir;

        reverseProxy.hosts.${service-name}.httpPort = webui-port;
      };
  };
}
