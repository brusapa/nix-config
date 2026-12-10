{ den, ... }:
{
  den.aspects.server = {
    includes = [
      den.aspects.tailscale-server
    ];

    nixos = { lib, ... }: {
      # Forwarding is on (Tailscale exit node, NAT for containers), so filter
      # it. Otherwise a host with legs in several networks (e.g. the IoT and
      # CCTV VLANs) routes between them.
      # Each aspect that needs forwarding allows its own traffic in
      # networking.firewall.extraForwardRules (tailscale-server, containers,
      # networking.nat).
      networking.firewall.filterForward = true;

      # Power management
      powerManagement = {
        cpuFreqGovernor = "powersave";
        powertop = {
          enable = true;
          # Keep the auto-tune savings except USB autosuspend, which can drop
          # devices such as the UPS (apcupsd) or Zigbee dongles
          postStart = ''
            for control in /sys/bus/usb/devices/*/power/control; do
              echo on > "$control"
            done
          '';
        };
      };
      # Same for USB devices plugged in after powertop ran
      services.udev.extraRules = ''
        ACTION=="add", SUBSYSTEM=="usb", TEST=="power/control", ATTR{power/control}="on"
      '';

      # Prevent suspension/hybernation
      systemd.sleep.settings.Sleep = {
        AllowSuspend = "no";
        AllowHibernation = "no";
        AllowHybridSleep = "no";
        AllowSuspendThenHibernate = "no";
      };

      # Networking
      networking = {
        useDHCP = true;
        useNetworkd = true;
      };
      systemd.network.wait-online = {
        enable = true;
        anyInterface = lib.mkDefault true;
      };
    };
  };
}
