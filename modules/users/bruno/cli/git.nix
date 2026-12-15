{
  den.aspects.bruno.cli.homeManager.programs.git = {
    enable = true;
    settings = {
      user = {
        name = "Bruno Santamaria";
        email = "brusapa@brusapa.com";
      };
      init.defaultBranch = "master";
      # Merge on pull conflicts
      pull.rebase = false;
      # Automatically track remote branch
      push.autoSetupRemote = true;
      # Fetch removed upstream branches
      fetch.prune = true;
    };
    lfs.enable = true;
    signing = {
      signByDefault = true;
      format = "ssh";
      key = "~/.ssh/id_ed25519_sk_rk_yubikey";
    };
  };
}
