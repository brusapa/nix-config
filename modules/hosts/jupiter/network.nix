{
  den.aspects.jupiter.nixos =
    { host, ... }:
    {
      # Fixed name for the uplink, matched by MAC. The firewall, NAT and
      # egress rules use it through host.wanInterface. The default networkd
      # DHCP config (networking.useDHCP) matches it regardless of the name.
      systemd.network.links."10-${host.wanInterface}" = {
        matchConfig.MACAddress = "9c:6b:00:9d:8c:11";
        linkConfig.Name = host.wanInterface;
      };
    };
}
