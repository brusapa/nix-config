{ den, ... }:
{
  # Media stack: the *arr services, qBittorrent behind a VPN and unpackerr.
  # The host only sets where the media and downloads live.
  den.aspects.servarr = {
    includes = [
      den.aspects.servarr-vpn
      den.aspects.qbittorrent
      den.aspects.jackett
      den.aspects.prowlarr
      den.aspects.radarr
      den.aspects.seerr
      den.aspects.sonarr
      den.aspects.unpackerr
    ];

    nixos =
      { config, lib, ... }:
      let
        inherit (lib) mkOption types;
        cfg = config.servarr;
      in
      {
        options.servarr = {
          mediaDir = mkOption {
            type = types.str;
            example = "/srv/media";
            description = "Root of the media library, shared by the media group.";
          };

          downloadsDir = mkOption {
            type = types.str;
            default = "${cfg.mediaDir}/torrents";
            defaultText = lib.literalExpression ''"''${config.servarr.mediaDir}/torrents"'';
            description = "Where qBittorrent saves finished downloads and unpackerr extracts them.";
          };

          incompleteDir = mkOption {
            type = types.nullOr types.str;
            default = null;
            description = ''
              Where qBittorrent keeps downloads in progress, mounted at
              /incoming in its container. Null to not mount any.
            '';
          };
        };

        config = {
          # Group of everything that reads or writes the media library
          users.groups.media.gid = 169;

          systemd.tmpfiles.rules = [
            "d ${cfg.mediaDir} 2775 root media - -"
          ];
        };
      };
  };
}
