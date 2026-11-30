{ self, nixpkgs, home-manager, stylix, system }:

# Evaluation/build check used by `nix flake check`. It renders a small NixOS
# machine with Stylix and SekaiPop enabled and a literal base16 scheme, then
# asserts the files the Home Manager module generates. This keeps the
# base16 -> five-colour bridge honest without needing a running desktop.
let
  pkgs = nixpkgs.legacyPackages.${system};
  homeManagerModule = import ./home-manager-module.nix { inherit self nixpkgs home-manager stylix; };
  nixosModule = import ./nixos-module.nix { inherit self nixpkgs home-manager stylix homeManagerModule; };

  scheme = {
    base00 = "1d2021";
    base01 = "3c3836";
    base02 = "504945";
    base03 = "665c54";
    base04 = "bdae93";
    base05 = "d5c4a1";
    base06 = "ebdbb2";
    base07 = "fbf1c7";
    base08 = "fb4934";
    base09 = "fe8019";
    base0A = "fabd2f";
    base0B = "b8bb26";
    base0C = "8ec07c";
    base0D = "83a598";
    base0E = "d3869b";
    base0F = "d65d0e";
  };

  eval = nixpkgs.lib.nixosSystem {
    inherit system;
    modules = [
      stylix.nixosModules.default
      nixosModule
      {
        stylix.enable = true;
        stylix.base16Scheme = scheme;
        users.users.stylix-test = {
          isNormalUser = true;
          home = "/home/stylix-test";
        };
        services.sekaipop = {
          enable = true;
          user = "stylix-test";
          stylix.enable = true;
        };
        system.stateVersion = "25.11";
      }
    ];
  };
  user = eval.config.home-manager.users.stylix-test;
  paletteFile = pkgs.writeText "sekaipop-custom-palette" user.xdg.stateFile."sekaipop/custom-palette".text;
  themeFile = pkgs.writeText "sekaipop-theme" user.xdg.stateFile."sekaipop/theme".text;
  darkFile = pkgs.writeText "sekaipop-dark" user.xdg.stateFile."sekaipop/dark".text;
  settingsFile = pkgs.writeText "sekaipop-settings" user.xdg.configFile."sekaipop/settings.json".text;
  kittyTarget = user.stylix.targets.kitty.enable;
in
pkgs.runCommand "sekaipop-stylix-state-check" { } ''
  set -eu
  cp ${paletteFile} custom-palette
  cp ${themeFile} theme
  cp ${darkFile} dark
  cp ${settingsFile} settings.json
  grep -Eq '^#[0-9a-fA-F]{6}(,#[0-9a-fA-F]{6}){4}$' custom-palette
  test "$(cat theme)" = custom
  test "$(cat dark)" = on
  grep -q '"systemTheme.sync":false' settings.json
  test "${if kittyTarget then "true" else "false"}" = false
  printf 'custom-palette: %s\ntheme: %s\n' "$(cat custom-palette)" "$(cat theme)" > $out
''
