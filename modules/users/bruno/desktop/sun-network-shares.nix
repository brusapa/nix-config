{ den, ... }:
{
  den.aspects.bruno.desktop = {

    includes = [
      den.aspects.samba-client
    ];

    provides.to-hosts.nixos = { config, ... }: {
      # Load the secrets
      sops = {
        secrets.bruno-smb-password = {
          key = "smb-password";
          sopsFile = ../secrets.yaml;
        };
        templates."bruno-cifs-credentials" = {
          content = ''
            username=bruno
            password=${config.sops.placeholder.bruno-smb-password}
          '';
          owner = "bruno";
        };
      };

      # SMB SUN Home Bruno
      fileSystems."/home/bruno/NAS/home" = {
        device = "//sun.brusapa.com/bruno";
        fsType = "cifs";
        options =
          let
            # this line prevents hanging on network split
            automount_opts = "x-systemd.automount,noauto,x-systemd.idle-timeout=60,x-systemd.device-timeout=5s,x-systemd.mount-timeout=5s";

          in
          [
            "${automount_opts},credentials=${
              config.sops.templates."bruno-cifs-credentials".path
            },uid=${toString config.users.users.bruno.uid},gid=${toString config.users.groups.users.gid}"
          ];
      };
    };
  };
}
