{ den, ... }:
{
  den.aspects.music-assistant = {
    includes = [
      den.aspects.reverse-proxy
    ];

    nixos =
      {
        config,
        host,
        ...
      }:
      {
        # Since NixOS 26.11 the package doesn't bundle upstream's shared API
        # credentials, so these providers need our own: a Spotify developer app
        # client ID and personal fanart.tv and TheAudioDB API keys.
        sops = {
          secrets = {
            "music-assistant/spotify-client-id" = { };
            "music-assistant/fanarttv-api-key" = { };
            "music-assistant/theaudiodb-api-key" = { };
          };
          templates."music-assistant-secrets.env" = {
            content = ''
              MASS_APP_VAR_SPOTIFY_CLIENT_ID=${config.sops.placeholder."music-assistant/spotify-client-id"}
              MASS_APP_VAR_FANARTTV_API_KEY=${config.sops.placeholder."music-assistant/fanarttv-api-key"}
              MASS_APP_VAR_THEAUDIODB_API_KEY=${config.sops.placeholder."music-assistant/theaudiodb-api-key"}
            '';
            restartUnits = [ "music-assistant.service" ];
          };
        };

        services.music-assistant = {
          enable = true;
          openFirewall = false;
          providers = [
            "spotify"
            "sonos"
            "sendspin"
            "jellyfin"
            "chromecast"
            "hass"
            "hass_players"
          ];
        };

        systemd.services.music-assistant.serviceConfig.EnvironmentFile =
          config.sops.templates."music-assistant-secrets.env".path;

        reverseProxy.hosts.musica.httpPort = 8095;

        # Open the TCP port to stream to the devices
        networking.firewall.interfaces.${host.wanInterface}.allowedTCPPorts = [ 8097 ];
      };
  };
}
