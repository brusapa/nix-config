{
  den.aspects.containers.nixos = { lib, config, ... }: {

    options.oci-containers.gatewayIp = lib.mkOption {
      type = lib.types.str;
      default = "10.88.0.1";
      description = "Default gateway for oci-containers network.";
    };

    config = {
      virtualisation = {
        containers.enable = true;
        podman = {
          enable = true;
          dockerCompat = true;
          dockerSocket.enable = true;
          defaultNetwork.settings = {
            dns_enabled = true;
            subnets = [
              {
                gateway = config.oci-containers.gatewayIp;
                subnet = "10.88.0.0/16";
              }
            ];
          };
        };
      };
      networking.firewall.interfaces."podman*".allowedUDPPorts = [ 53 ];
      # No oifname: containers must also reach other networks of the host
      # (e.g. Frigate -> cameras in the CCTV VLAN)
      networking.firewall.extraForwardRules = lib.optionalString config.networking.firewall.filterForward ''
        iifname "podman*" accept comment "Podman containers"
      '';
    };
  };
}
