{ den, ... }:
{
  den.aspects.sun = {
    includes = [
      den.aspects.home-assistant
      den.aspects.mqtt
      den.aspects.matter-server
      den.aspects.influxdb
      den.aspects.music-assistant
      den.aspects.esphome
    ];

    nixos =
      { config, pkgs, ... }:
      let
        vars = {
          zigbee2mqtt = {
            port = 8081;
            trastero-port = 8082;
          };
        };
      in
      {
        # Import the needed secrets
        sops = {
          secrets = {
            "influxdb/homeassistant-token" = {
              owner = "influxdb2";
            };
          };
        };

        virtualisation.oci-containers.containers = {
          zigbee2mqtt = {
            volumes = [
              "/var/lib/home-assistant/zigbee2mqtt:/app/data"
            ];
            environment.TZ = "Europe/Madrid";
            # Note: The image will not be updated on rebuilds, unless the version label changes
            # update-image: ^[0-9]+\.[0-9]+\.[0-9]+$
            image = "ghcr.io/koenkk/zigbee2mqtt:2.14.3";
            ports = [
              "127.0.0.1:${toString vars.zigbee2mqtt.port}:8080" # Zigbee2MQTT web interface
            ];
          };

          zigbee2mqtt-trastero = {
            volumes = [
              "/var/lib/home-assistant/zigbee2mqtt-trastero:/app/data"
            ];
            environment.TZ = "Europe/Madrid";
            # update-image: ^[0-9]+\.[0-9]+\.[0-9]+$
            image = "ghcr.io/koenkk/zigbee2mqtt:2.14.3";
            ports = [
              "127.0.0.1:${toString vars.zigbee2mqtt.trastero-port}:8080"
            ];
          };
        };

        home-assistant.backupPath = "/zstorage/internal-backups/home-assistant";

        # Open 1400 port for home assistant sonos integration
        networking.firewall.allowedTCPPorts = [ 1400 ];

        services.matterjs-server = {
          # fija explícitamente la dirección y el puerto que espera tu HA (ws://…:5580/ws)
          extraArgs = [
            "--primary-interface"
            "iotVlan"
          ];
        };

        # DB for historic data
        services.influxdb2.provision.organizations = {
          homeassistant = {
            description = "Home assistant organization";
            buckets.history = {
              description = "Historic data from home assistant";
              retention = 31536000; # 1 year
            };
            auths.homeassistant-token = {
              writeBuckets = [ "history" ];
              tokenFile = config.sops.secrets."influxdb/homeassistant-token".path;
            };
          };
        };

        reverseProxy.hosts = {
          casa.httpPort = 8123;
          zigbee2mqtt.httpPort = vars.zigbee2mqtt.port;
          zigbee2mqtt-trastero.httpPort = vars.zigbee2mqtt.trastero-port;
        };

        # TODO: Preparar alternativa a backup
        # backup-offsite-landabarri.job.home-assistant = {
        #   paths = [
        #     "/zstorage/backups/home-assistant"
        #     "/var/lib/home-assistant/zigbee2mqtt"
        #     "/var/lib/home-assistant/zigbee2mqtt-trastero"
        #   ];
        # };

        # For wake on lan devices
        environment.systemPackages = [
          pkgs.wakeonlan
          (pkgs.writeShellScriptBin "wake-on-mars" ''
            wakeonlan -i 10.80.0.255 a0:ad:9f:14:50:ea
          '')
        ];
      };
  };
}
