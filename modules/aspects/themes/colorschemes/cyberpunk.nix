let
  feature = "cyberpunk";
in
{ den, ... }:
{
  den.aspects.${feature} = {
    nixos =
      { pkgs, ... }:
      {
        stylix.base16Scheme = ../schemes/tokyodark-terminal.yaml;
      };
    homeManager =
      { pkgs, ... }:
      {
        stylix.base16Scheme = ../schemes/tokyodark-terminal.yaml;
      };
  };

}
