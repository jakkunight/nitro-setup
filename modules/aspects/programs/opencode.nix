let
  feature = "opencode";
in
{ den, ... }:
{
  den.aspects.${feature} = {
    nixos =
      { pkgs, ... }:
      {
        environment.systemPackages = with pkgs; [
          opencode
        ];
      };
    homeManager =
      { pkgs, lib, ... }:
      {
        programs.opencode = {
          enable = true;
          # Stylix targets OpenCode 1's tui.json. OpenCode 2 ignores it and
          # reads the terminal theme from cli.json instead.
          tui = lib.mkForce { };
          cli = {
            theme = {
              name = "stylix";
              mode = "system";
            };
          };
        };
      };
  };

}
