let
  feature = "ventoy";
in
{ den, ... }:
{
  den.aspects.${feature} = {
    nixos =
      { pkgs, ... }:
      {
        nixpkgs.config.allowUnfree = true;
        nixpkgs.config.permittedInsecurePackages = with pkgs; [
          ventoy-full-gtk
        ];
        environment.systemPackages = with pkgs; [
          ventoy-full-gtk
        ];
      };
    homeManager =
      { pkgs, ... }:
      {
        nixpkgs.config.allowUnfree = true;
        nixpkgs.config.permittedInsecurePackages = [
          "ventoy-gtk3-1.1.17"
        ];
        home.packages = with pkgs; [
          ventoy-full-gtk
        ];
      };
  };
}
