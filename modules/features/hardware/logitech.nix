{
  den.aspects.logitech = {
    nixos = { pkgs, ... }: {
      hardware.logitech.wireless.enable = true;
      programs.solaar.enable = true;

      environment.systemPackages = [
        pkgs.piper
      ];

      services.ratbagd.enable = true;
    };
  };
}
