{ den, ... }: {
  den.aspects.esphome = {
    includes = [
      den.aspects.reverse-proxy
    ];

    nixos = { config, ... }: {
      services.esphome = {
        enable = true;
        address = "127.0.0.1";
      };

      reverseProxy.hosts.esphome.httpPort = config.services.esphome.port;
    };
  };
}
