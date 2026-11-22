{
  self,
  inputs,
  ...
}: {
  # Still needed for home-manager to generate font-config apparently
  flake.nixosModules.allowGtk2 = {
    nixpkgs.config.problems.handlers = {
      "gtk+".broken = "warn";
    };
  };
}
