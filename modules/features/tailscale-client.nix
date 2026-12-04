{
  den.aspects.tailscale-client.nixos = { config, lib, ... }: {
    services.tailscale = {
      enable = true;
      # Opens the Tailscale UDP port
      openFirewall = true;
      useRoutingFeatures = lib.mkDefault "client";
    };

    # Always allow traffic from your Tailscale network
    networking.firewall.trustedInterfaces = [ config.services.tailscale.interfaceName ];

    # Force tailscaled to use nftables (Critical for clean nftables-only systems)
    # This avoids the "iptables-compat" translation layer issues.
    systemd.services.tailscaled.serviceConfig.Environment = [
      "TS_DEBUG_FIREWALL_MODE=nftables"
    ];
  };
}
