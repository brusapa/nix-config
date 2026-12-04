{ den, ... }:
{
  den.aspects.jupiter = {
    includes = [
      den.aspects.mqtt
      den.aspects.home-assistant
      den.aspects.frigate
    ];

    nixos = {
      home-assistant.subdomain = "casa";
      frigate = {
        hwaccel-driver = "radeonsi";
        media-path = "/znvme/frigate";
      };
    };
  };
}
