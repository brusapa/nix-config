{ den, ... }:
{
  den.hosts.x86_64-linux.saturn = {
    role = "server";
    users.bruno = { };
    swapSizeGiB = 32;
    wanInterface = "lanDefault";
  };

  den.aspects.saturn = {
    includes = [
      # Role
      den.aspects.server

      # Other features
      den.aspects.comin
      den.aspects.secure-boot
      den.aspects.reverse-proxy
      den.aspects.acme
      den.aspects.containers
      den.aspects.zfs
      den.aspects.mqtt
      den.aspects.zigbee2mqtt
      den.aspects.home-assistant

      # Hardware
      den.aspects.intel-cpu
      den.aspects.apcupsd
      den.aspects.smart
    ];

    nixos = {
      # Unique host identifier used for ZFS
      networking.hostId = "51a04533";

      # Release this host was installed with. Don't change it on upgrades.
      system.stateVersion = "26.05";

      sops.defaultSopsFile = ./secrets.yaml;

      reverseProxy.baseDomain = "sonabia.brusapa.com";

      # Home assistant
      zigbee2mqtt = {
        zigbeecasa.port = 8080;
        zigbeegaraje.port = 8081;
      };

    };
  };
}
