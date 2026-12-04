let
  feature = "synth-midnight-dark";
in
{ den, ... }:
{
  den.aspects.${feature} = {
    nixos =
      { pkgs, ... }:
      {
        stylix.base16Scheme = ../schemes/synth-midnight-dark.yaml;
      };
    homeManager =
      { pkgs, ... }:
      {
        stylix.base16Scheme = ../schemes/synth-midnight-dark.yaml;
      };
  };

}
