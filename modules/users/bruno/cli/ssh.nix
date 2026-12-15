{
  den.aspects.bruno.cli.homeManager =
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
    in
    {
      home.file = {
        ".ssh/id_ed25519_sk_rk_yubikey.pub".source = ../ssh-keys/yubikey5c-resident.pub;
        ".ssh/id_ed25519_sk_rk_yubikey-backup.pub".source = ../ssh-keys/yubikey-backup-resident.pub;
      };

      sops.secrets."ssh-yubikey-handle" = {
        owner = "bruno";
        mode = "0600";
        path = "/home/bruno/.ssh/id_ed25519_sk_rk_yubikey";
      };

      programs.ssh = {
        enable = true;
        enableDefaultConfig = false;

        settings = lib.genAttrs myHosts (host: {
          HostName = "${host}.brusapa.com";
          User = "bruno";
          ForwardAgent = "yes";
          StreamLocalBindUnlink = "yes";
        });
      };
    };
}
