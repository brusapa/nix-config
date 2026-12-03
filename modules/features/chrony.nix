{
  den.aspects.chrony.nixos = {
    services.chrony = {
      enable = true;
      servers = [
        "time.cloudflare.com"
        "nts.netnod.se"
        "ptbtime1.ptb.de"
        "ptbtime4.ptb.de"
      ];
      enableNTS = true;
      extraConfig = ''
        allow 10.80.0.0/16
        allow 100.64.0.0/10
        local stratum 10 orphan
        makestep 1.0 3
      '';
    };

    networking.firewall.allowedUDPPorts = [ 123 ];
  };
}
