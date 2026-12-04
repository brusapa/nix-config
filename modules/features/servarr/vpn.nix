{
  # Gluetun VPN container. Other servarr containers join its network
  # namespace (--network=container:servarr-vpn) and publish their ports here.
  den.aspects.servarr-vpn.nixos =
    { config, ... }:
    let
      config-path = "/var/lib/gluetun";
    in
    {
      # Read from the host's default sops file
      sops = {
        secrets."servarr-gluetun/wireguard-private-key" = { };
        templates."servarr-vpn-secrets.env" = {
          content = ''
            WIREGUARD_PRIVATE_KEY=${config.sops.placeholder."servarr-gluetun/wireguard-private-key"}
          '';
        };
      };

      systemd.tmpfiles.rules = [
        "d ${config-path} 0750 root root -"
      ];

      virtualisation.oci-containers.containers.servarr-vpn = {
        # update-image: ^v[0-9]+\.[0-9]+\.[0-9]+$
        image = "docker.io/qmcgaw/gluetun:v3.41.3";

        extraOptions = [
          "--cap-add=net_admin"
        ];

        devices = [
          "/dev/net/tun:/dev/net/tun"
        ];

        volumes = [
          "${config-path}:/gluetun"
        ];

        environment = {
          TZ = "Europe/Madrid";
          VPN_SERVICE_PROVIDER = "protonvpn";
          VPN_TYPE = "wireguard";
          PORT_FORWARD_ONLY = "on";
          VPN_PORT_FORWARDING = "on";
        };

        environmentFiles = [
          config.sops.templates."servarr-vpn-secrets.env".path
        ];
      };
    };
}
