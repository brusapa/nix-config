{ den, ... }:
{
  den.hosts.x86_64-linux.jupiter = {
    role = "server";
    users = {
      bruno = { };
    };
    swapSizeGiB = 32;
    wanInterface = "lanDefault";
  };

  den.aspects.jupiter = {
    includes = [
      # Role
      den.aspects.server

      # Other features
      den.aspects.comin
      den.aspects.secure-boot
      den.aspects.acme
      den.aspects.zfs
      den.aspects.containers
      den.aspects.reverse-proxy
      den.aspects.beszelAgent

      # Hardware
      den.aspects.amd-cpu
      den.aspects.apcupsd
      den.aspects.smart
    ];

    nixos = {
      # ZFS related options
      zfs = {
        extraPools = [
          "znvme"
          "zleioa"
        ];
      };
      # Only unlock the pools' own encryption roots at boot. The raw-received
      # sun backups (zleioa/sun/*) have their own keys (keylocation=prompt)
      # and must stay locked, so they are left out.
      boot.zfs.requestEncryptionCredentials = [
        "znvme"
        "zleioa"
      ];
      # Unique host identifier used for ZFS
      networking.hostId = "e5501645";

      sops.defaultSopsFile = ./secrets.yaml;

      reverseProxy.baseDomain = "leioa.brusapa.com";

      system.stateVersion = "24.05";
    };
  };
}
