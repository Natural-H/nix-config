{
  self,
  inputs,
  ...
}: let
  hostname = "nix-thinkbook16";
in {
  flake.nixosConfigurations.${hostname} = inputs.nixpkgs.lib.nixosSystem {
    specialArgs = {
      isWsl = false;
    };

    modules = [
      self.nixosModules.nixThinkbookConfig
      self.nixosModules.kdeplasma
      self.nixosModules.nix-gc
      self.nixosModules.nix-linker
      self.nixosModules.fonts
      inputs.flatpaks.nixosModules.nix-flatpak
      inputs.home-manager.nixosModules.home-manager
      self.nixosModules.home-manager
      self.nixosModules.sops-nix
      inputs.sops-nix.nixosModules.sops
      self.nixosModules.allowGtk2
      {
        nixpkgs.config.allowUnfree = true;
        nixpkgs.config.rocmSupport = true;
        networking.hostName = hostname;
        system.stateVersion = "26.05";
      }
    ];
  };
}
