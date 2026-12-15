{
  den.aspects.matter-server.nixos = {
    services.matterjs-server = {
      enable = true;
      # Nabu Casa's vendor ID (0x134B), the one Home Assistant uses
      extraArgs = [
        "--vendorid"
        "4939"
        "--primary-interface"
        "iotVlan"
      ];
    };
    # Open mDNS on firewall for the matter server
    networking.firewall.interfaces.iotVlan.allowedUDPPorts = [ 5353 ];
  };
}
