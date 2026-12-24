{
  den.aspects.bruno.cli = {
    homeManager =
      { lib, ... }:
      let
        myHosts = [
          "jupiter"
          "mars"
          "mercury"
          "pluto"
          "saturn"
          "sun"
          "uranus"
          "venus"
          "hermes"
        ];
      
        # Hosts cuyo usuario no es "bruno"
        hostUsers = {
          hermes = "hermes";
        };
      in
      {
        home.file = {
          ".ssh/id_ed25519_sk_rk_yubikey.pub".source = ../ssh-keys/yubikey5c-resident.pub;
          ".ssh/id_ed25519_sk_rk_yubikey-backup.pub".source = ../ssh-keys/yubikey-backup-resident.pub;
        };

        programs.ssh = {
          enable = true;
          enableDefaultConfig = false;

          settings =
            lib.genAttrs myHosts (host: {
              HostName = "${host}.brusapa.com";
              User = hostUsers.${host} or "bruno";
              ForwardAgent = "yes";
              StreamLocalBindUnlink = "yes";
            })
            // {
              "*".IdentityFile = "~/.ssh/id_ed25519_sk_rk_yubikey";
            };
        };
      };

    provides.to-hosts.nixos = { config, ... }: {
      sops.secrets."ssh-yubikey-handle" = {
        owner = "bruno";
        mode = "0600";
        sopsFile = ../secrets.yaml;
        path = "${config.users.users.bruno.home}/.ssh/id_ed25519_sk_rk_yubikey";
      };
    };
  };
}
