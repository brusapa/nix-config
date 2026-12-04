{
  den.aspects.intel-gpu-hw-acceleration.nixos = { pkgs, ... }: {
    environment.sessionVariables = {
      LIBVA_DRIVER_NAME = "iHD";
    };
    hardware = {
      intel-gpu-tools.enable = true;
      graphics = {
        enable = true;
        extraPackages = with pkgs; [
          intel-media-driver
          libva-vdpau-driver
          intel-compute-runtime
          vpl-gpu-rt # QSV on 11th gen or newer
        ];
      };
    };
  };
}
