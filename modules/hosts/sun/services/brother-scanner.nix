{
  den.aspects.sun.nixos =
    { config, ... }:
    let
      vars.hostIpAddress = "10.80.0.15";
    in
    {
      virtualisation.oci-containers.containers.brother-scanner = {
        # update-image: ^v[0-9]+\.[0-9]+\.[0-9]+$
        image = "ghcr.io/philippmundhenk/brotherscannerdocker:v2.2.0";

        ports = [
          "${vars.hostIpAddress}:54925:54925/udp" # For scanner tools
          "${vars.hostIpAddress}:54921:54921" # For scanner tools
          "${vars.hostIpAddress}:161:161/udp" # For scanner tools
        ];

        volumes = [
          "${config.services.paperless.consumptionDir}:/scans"
        ];

        environment = {
          "NAME" = "Estudio";
          "MODEL" = "MFC-L2710DW";
          "IPADDRESS" = "10.80.0.30";
          "UID" = toString config.users.users.${config.services.paperless.user}.uid;
          "GID" = toString config.users.groups.${config.services.paperless.user}.gid;
          "TZ" = "Europe/Madrid";
          "HOST_IPADDRESS" = vars.hostIpAddress;
        };

        extraOptions = [ "--no-healthcheck" ];
      };
    };
}
