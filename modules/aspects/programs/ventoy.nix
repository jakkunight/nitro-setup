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
        nixpkgs.config.permittedInsecurePackages = [
          "ventoy-1.1.18"
        ];
        environment.systemPackages = with pkgs; [
          ventoy-full
        ];
      };
    homeManager =
      { pkgs, ... }:
      {
        nixpkgs.config.allowUnfree = true;
        nixpkgs.config.permittedInsecurePackages = [
          "ventoy-1.1.18"
        ];
        home.packages = with pkgs; [
          ventoy-full
        ];
      };
  };
}
