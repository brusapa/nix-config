{
  den.aspects.matter-server.nixos = {
    services.matter-server = {
      enable = false;
      openFirewall = true;
    };
    services.matterjs-server = {
      enable = true;
      # fija explícitamente la dirección y el puerto que espera tu HA (ws://…:5580/ws)
      extraArgs = [
        "--vendorid"
        "4939"
      ];
    };
    # Open mDNS on firewall for the matter server
    networking.firewall.allowedUDPPorts = [ 5353 ];
  };
}
