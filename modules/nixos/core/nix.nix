{
  nix = {
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      auto-optimise-store = true;

      # Download what CI has already built instead of compiling it again
      extra-substituters = [ "https://shdctx.cachix.org" ];
      extra-trusted-public-keys = [ "shdctx.cachix.org-1:oqWi9CrRIr02yPsn95hFAYFExame6zOoSOGwHZM+LNQ=" ];
    };

    # Delete old generations regularly, because the auto-update creates a new
    # one whenever the repository changed
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 14d";
    };
  };

  # Allow apps that aren't open source (Steam, Discord, ...)
  nixpkgs.config.allowUnfree = true;

  # Needed to clone and update this repository
  programs.git.enable = true;
}
