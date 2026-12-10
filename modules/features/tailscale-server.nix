{ den, ... }:
{
  den.aspects.tailscale-server = {
    includes = [
      den.aspects.tailscale-client
    ];

    nixos =
      {
        config,
        lib,
        host,
        ...
      }:
      {
        services.tailscale = {
          extraSetFlags = [ "--advertise-exit-node" ];
          useRoutingFeatures = "server";
        };

        networking.firewall = {
          # https://wiki.nixos.org/wiki/Tailscale#No_internet_when_using_exit_node
          checkReversePath = "loose";

          # Exit node traffic only leaves through the uplink (any interface if
          # the host doesn't declare it)
          extraForwardRules = lib.optionalString config.networking.firewall.filterForward ''
            iifname "${config.services.tailscale.interfaceName}" ${
              lib.optionalString (host.wanInterface != null) ''oifname "${host.wanInterface}" ''
            }accept comment "Tailscale exit node"
          '';
        };
      };
  };
}
