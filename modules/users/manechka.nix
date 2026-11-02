let
  user = "manechka";
  importAspect = import ../_lib/aspect-class.nix;
in
{ den, ... }:
{
  den.aspects.${user} = {
    nixos.imports = map (importAspect "nixos") [
      den.aspects."${user}-account"
    ];
  };
}
