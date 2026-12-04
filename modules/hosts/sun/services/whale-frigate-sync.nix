{
  den.aspects.sun.nixos =
    {
      config,
      pkgs,
      lib,
      ...
    }:
    let
      local-path = "/mnt/satassd/whale-frigate-sync";
      local-user = "whale-frigate-sync";
      remote-host = "saturn.brusapa.com";
      remote-user = "sun-frigate-sync";
      remote-path = "/mnt/hdd1/frigate_storage/recordings";
    in
    {
      sops.secrets."whale-frigate-backup/ssh-private-key" = {
        sopsFile = ../secrets.yaml;
        owner = local-user;
        mode = "0600";
      };

      users.groups.${local-user} = { };
      users.users.${local-user} = {
        isSystemUser = true;
        group = local-user;
        shell = pkgs.bashInteractive;
        description = "Backup user for whale frigate recordings";
      };

      systemd.tmpfiles.rules = [
        "d ${local-path} 0750 ${local-user} ${local-user} -"
      ];

      # Host key of the old (Ubuntu) saturn. It changes when saturn is
      # reinstalled with NixOS: update it then, or remove this sync.
      programs.ssh.knownHosts.whale-saturn = {
        hostNames = [ remote-host ];
        publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINebkujAzD5jaoQwvzjPXSqCCo3Y0RGhBZoV/mlUewpz";
      };

      systemd.services."whale-frigate-sync" = {
        description = "Pull whale frigate recordings via rsync";
        restartIfChanged = false;
        # Don't sync to the root filesystem if the SATA SSD isn't mounted
        unitConfig.RequiresMountsFor = [ local-path ];
        serviceConfig = {
          Type = "oneshot";
          User = local-user;
          Group = local-user;
          TimeoutStartSec = "2h";
        };

        path = [
          pkgs.rsync
          pkgs.openssh
        ];

        script = ''
          rsync -a --delete --bwlimit=10000 --timeout=120 \
            -e "ssh -i ${
              config.sops.secrets."whale-frigate-backup/ssh-private-key".path
            } -o StrictHostKeyChecking=yes -o UserKnownHostsFile=/dev/null -o ConnectTimeout=15 -o ServerAliveInterval=15 -o ServerAliveCountMax=4" \
            ${remote-user}@${remote-host}:${remote-path} \
            ${local-path}
        '';
      };

      systemd.timers."whale-frigate-sync" = {
        description = "Run whale frigate rsync backup periodically";
        wantedBy = [ "timers.target" ];
        timerConfig = {
          OnBootSec = "5m";
          OnUnitInactiveSec = "1m";
          Unit = "whale-frigate-sync.service";
        };
      };
    };
}
