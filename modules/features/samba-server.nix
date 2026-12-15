{
  den.aspects.samba-server.nixos =
    {
      config,
      lib,
      host,
      ...
    }:
    {
      services.samba = {
        enable = true;
        openFirewall = false;
        settings = {
          global = {
            "workgroup" = "WORKGROUP";
            "server string" = config.networking.hostName;
            "netbios name" = config.networking.hostName;
            "invalid users" = [
              "root"
            ];
            "passwd program" = "/run/wrappers/bin/passwd %u";
            security = "user";
            "server min protocol" = "SMB2_02";
            "smb ports" = "445";
            "disable netbios" = "yes";

            # Optimizations for macOS y ZFS (Fruit module)
            "vfs objects" = "catia fruit streams_xattr";
            "fruit:metadata" = "stream";
            "fruit:model" = "MacSamba";
            "fruit:posix_rename" = "yes";
            "fruit:veto_appledouble" = "no";
            "fruit:nfs_aces" = "no";
            "fruit:wipe_intentionally_left_blank_rfork" = "yes";
            "fruit:delete_empty_adfiles" = "yes";
          };
        };
      };

      networking.firewall.interfaces =
        lib.genAttrs
          (
            [
              host.wanInterface
            ]
            ++ lib.optionals config.services.tailscale.enable [
              config.services.tailscale.interfaceName
            ]
          )
          (_: {
            allowedTCPPorts = [ 445 ];
          });
    };
}
