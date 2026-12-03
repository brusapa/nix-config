{
  den.aspects.quiet-boot = {
    nixos = {
      boot = {
        consoleLogLevel = 0;
        kernelParams = [
          "quiet"
          "udev.log_level=3"
        ];
        plymouth = {
          enable = true;
          theme = "breeze";
        };
      };
    };
  };
}
