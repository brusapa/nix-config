{
  den.aspects.gnupg-agent.nixos = {
    programs.gnupg.agent = {
      enable = true;
      settings = {
        default-cache-ttl = 60;
        max-cache-ttl = 120;
      };
    };
  };
}
