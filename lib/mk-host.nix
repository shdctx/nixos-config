# Builds the NixOS system of one device from hosts/<hostName>/default.nix.
{ self, inputs }:
hostName:
inputs.nixpkgs.lib.nixosSystem {
  specialArgs = { inherit inputs; };
  modules = [
    inputs.home-manager.nixosModules.home-manager
    inputs.disko.nixosModules.disko
    ../modules/nixos
    ../hosts/${hostName}
    {
      networking.hostName = hostName;
      # `nixos-version --configuration-revision` shows the commit the system was built from
      system.configurationRevision = self.rev or self.dirtyRev or null;
    }
  ];
}
