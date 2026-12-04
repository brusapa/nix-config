{
  den.aspects.smart = {
    nixos =
      {
        pkgs,
        ...
      }:
      {
        environment.systemPackages = with pkgs; [
          smartmontools # SMART cli support
        ];

        # SMART checks. Mail notifications are on by default only on hosts with
        # a sendmail (mail-server aspect); elsewhere they only go to the journal.
        services.smartd.enable = true;
      };
  };
}
