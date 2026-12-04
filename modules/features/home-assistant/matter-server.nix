{
  den.aspects.matter-server.nixos = {
    services.matterjs-server = {
      enable = true;
      # Nabu Casa's vendor ID (0x134B), the one Home Assistant uses
      extraArgs = [
        "--vendorid"
        "4939"
      ];
    };
    # Open mDNS on firewall for the matter server
    networking.firewall.allowedUDPPorts = [ 5353 ];
  };
}
