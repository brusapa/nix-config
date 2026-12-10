{ lib, ... }:
{
  den.schema.host = { host, lib, ... }: {
    options = {
      role = lib.mkOption {
        type = lib.types.enum [
          "server"
          "workstation"
        ];
        default = "server";
        description = "Define the main intended usage of the host";
      };
      wanInterface = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        example = "eno1";
        description = ''
          Interface with the default route (uplink to the LAN/internet).
          Used for NAT, forward filtering and egress rules. Null if unknown.
        '';
      };
      swapSizeGiB = lib.mkOption {
        type = lib.types.int;
        description = "Swapfile size in GiB for this host";
      };
    };
  };
}
