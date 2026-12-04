let
  feature = "pandora";
in
{ den, ... }:
{
  den.aspects.${feature} = {
    nixos = { pkgs, ... }: {
      stylix.base16Scheme = ../schemes/pandora.yaml;
    };
    homeManager = { pkgs, ... }: {
      stylix.base16Scheme = ../schemes/pandora.yaml;
    };
  };

}
