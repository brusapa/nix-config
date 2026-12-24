{ den, ... }:
{
  den.hosts.x86_64-linux.mars = {
    role = "workstation";
    users = {
      bruno = { };
      gurenda = { };
    };
    swapSizeGiB = 64;
  };

  den.aspects.mars = {
    includes = [
      # Role
      den.aspects.workstation

      # Other features
      den.aspects.comin
      den.aspects.gaming
      den.aspects.sunshine
      den.aspects.containers

      # Hardware
      den.aspects.amd-cpu
      den.aspects.amd-gpu
      den.aspects.bluetooth
      den.aspects.logitech
      den.aspects.keychron
      den.aspects.brother-printer
    ];

    nixos =
      {
        pkgs,
        lib,
        config,
        ...
      }:
      {
        environment.systemPackages = with pkgs; [
          lm_sensors
          furmark
        ];

        # Unique host identifier used for ZFS
        networking.hostId = "c66a2250";

        # Release this host was installed with. Don't change it on upgrades.
        system.stateVersion = "26.11";

        # Enable Wake On Lan
        networking.interfaces.eno1.wakeOnLan.enable = true;

        # GPU
        # Control GPU fans and undervolt
        hardware.amdgpu.overdrive.enable = true;
        services.lact = {
          enable = true;
          settings = {
            version = 7;
            daemon = {
              log_level = "info";
              admin_group = "wheel";
              disable_clocks_cleanup = false;
            };
            apply_settings_timer = 5;
            gpus = {
              "1002:7550-1043:0618-0000:03:00.0" = {
                fan_control_enabled = false;
                pmfw_options = {
                  zero_rpm = true;
                };
                performance_level = "auto";
                voltage_offset = -75;
              };
            };
            current_profile = null;
            auto_switch_profiles = false;
          };
        };
      };

    homeManager.home.stateVersion = "26.11";
  };
}
