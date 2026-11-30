let
  feature = "nushell";
in
{ den, ... }:
{
  den.aspects.${feature} = {
    nixos =
      { pkgs, ... }:
      {
        environment.systemPackages = with pkgs; [
          nushell
        ];
      };
    homeManager =
      { pkgs, ... }:
      {
        programs.nushell = {
          enable = true;
          # Keep the pre-26.11 behaviour (do not import session variables).
          loadSessionVariables = false;
        };
      };
  };

}
