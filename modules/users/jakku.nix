let
  user = "jakku";
  importAspect = import ../_lib/aspect-class.nix;
in
{ den, ... }:
{
  den.aspects.${user} = {
    nixos.imports = map (importAspect "nixos") [
      den.aspects."${user}-account"
      den.aspects."${user}-os"
    ];
    homeManager.imports = map (importAspect "homeManager") [
      den.aspects."${user}-home"
    ];
  };

  # Host-qualified standalone home. Den resolves both
  # den.aspects."jakku@nitro" (host-specific) and den.aspects.jakku (shared)
  # for it; the bare `jakku` home could not express that distinction. The
  # flake output name is kept as homeConfigurations.jakku via intoAttr.
  den.homes.x86_64-linux."${user}@nitro" = {
    intoAttr = [
      "homeConfigurations"
      user
    ];
    includes = [
      den.aspects.stylix-standalone-hm
      den.aspects.standalone-home
    ];
  };
}
