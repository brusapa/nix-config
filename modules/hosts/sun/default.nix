{ den, ... }:
{
  den.hosts.x86_64-linux.sun = {
    role = "server";
    users = {
      bruno = { };
      gurenda = { };
      ramon = { };
    };
    swapSizeGiB = 32;
    wanInterface = "lan2s1g";
  };

  den.aspects.sun = {
    includes = [
      # Role
      den.aspects.server

      # Other features
      den.aspects.comin
      den.aspects.secure-boot
      den.aspects.zfs
      den.aspects.containers
      den.aspects.reverse-proxy
      den.aspects.mail-server
      den.aspects.wallos
      den.aspects.pocket-id
      den.aspects.immich
      den.aspects.acme
      den.aspects.dawarich
      den.aspects.karakeep
      den.aspects.pangolin-client
      den.aspects.actual-budget
      den.aspects.couchdb
      den.aspects.atticd
      den.aspects.paperless
      den.aspects.servarr
      den.aspects.beszelHub
      den.aspects.beszelAgent
      den.aspects.miniflux
      den.aspects.romm
      den.aspects.forgejo
      den.aspects.chrony

      # Hardware
      den.aspects.intel-cpu
      den.aspects.intel-gpu-hw-acceleration
      den.aspects.apcupsd
      den.aspects.smart
    ];

    nixos = {

      # Mount internal backup and sata ssd disks. nofail: boot even if one of
      # them is missing; the services that use them wait for the mount instead
      # (RequiresMountsFor).
      environment.etc."crypttab".text = ''
        cryptbackup /dev/disk/by-id/nvme-CT4000P3SSD8_2336E8744EB7-part1 /root/internalBackup.key nofail
        cryptsatassd /dev/disk/by-id/ata-SanDisk_SDSSDH3_2T00_23212E800066 /root/satassd.key nofail
      '';
      fileSystems."/mnt/internalBackup" = {
        device = "/dev/mapper/cryptbackup";
        fsType = "ext4";
        options = [ "nofail" ];
      };
      fileSystems."/mnt/satassd" = {
        device = "/dev/mapper/cryptsatassd";
        fsType = "ext4";
        options = [ "nofail" ];
      };

      # ZFS related options
      zfs = {
        extraPools = [
          "zstorage"
          # Local disk with the backups of zstorage (backup-to-saturn)
          "zsaturn"
        ];
        autoSnapshots = [
          {
            pool = "zstorage";
            datasets = [
              "users"
              "paperless"
              "photos"
              "internal-backups"
            ];
          }
        ];
        pullerAuthorizedSshKeys = [
          ../jupiter/zfspuller-key.pub
          ../uranus/zfspuller-key.pub
        ];
      };
      # Only unlock zstorage's encryption roots at boot (keylocation is a key
      # file). The raw-received backups in zsaturn (zsaturn/sun/*) have their
      # own keys (keylocation=prompt) and must stay locked. Add any new
      # encryption root of zstorage here.
      boot.zfs.requestEncryptionCredentials = map (dataset: "zstorage/${dataset}") [
        "internal-backups"
        "jupiter-immich"
        "jupiter-users"
        "media"
        "paperless"
        "photos"
        "users"
      ];
      # Unique host identifier used for ZFS
      networking.hostId = "696795a0";

      sops.defaultSopsFile = ./secrets.yaml;

      # NTP server for the LAN
      chrony.allowedNetworks = [ "10.80.0.0/16" ];

      # Servarr stack
      users.groups.media.members = [ "bruno" ];
      servarr = {
        mediaDir = "/zstorage/media";
        incompleteDir = "/mnt/internalBackup/downloads/torrent";
      };

      # Immich configuration
      services.immich.mediaLocation = "/zstorage/photos";

      # Paperless configuration
      paperless = {
        enableGmail = true;
        backupPath = "/zstorage/internal-backups/paperless";
      };
      services.paperless = {
        dataDir = "/zstorage/paperless";
        settings.PAPERLESS_ADMIN_USER = "bruno";
      };

      reverseProxy = {
        baseDomain = "berango.brusapa.com";
        hosts = {
          router = {
            ip = "10.80.0.1";
            httpsPort = 443;
          };
          "router.trastero" = {
            ip = "10.80.9.1";
            httpsPort = 443;
          };
        };
      };

      system.stateVersion = "24.05";
    };
  };
}
