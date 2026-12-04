{
  den.aspects.chrony.nixos =
    { config, lib, ... }:
    {
      options.chrony.allowedNetworks = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        example = [ "192.168.1.0/24" ];
        description = "Networks allowed to use this host as NTP server, besides the tailnet.";
      };

      config = {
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
            ${lib.concatMapStrings (net: "allow ${net}\n") config.chrony.allowedNetworks}allow 100.64.0.0/10
            local stratum 10 orphan
            makestep 1.0 3
          '';
        };

        networking.firewall.allowedUDPPorts = [ 123 ];
      };
    };
}
