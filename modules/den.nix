{
  inputs,
  lib,
  den,
  ...
}:
{
  imports = [
    inputs.den.flakeModule
  ];

  den.schema.user.classes = lib.mkDefault [ "homeManager" ];

  # Users contribute host-level config (their `nixos` aspect) and what they
  # provide to their hosts. Include both batteries explicitly on every host
  # and opt out of den's transition defaults (which end 2027-01-01).
  den.schema.host.includes = [
    den.batteries.user-aspects
    den.batteries.mutual-provider
  ];
  den.migrations.user-host-content.acknowledged = true;

  den.default = {
    includes = [
      den.batteries.define-user
      den.batteries.hostname
    ];

    nixos =
      { pkgs, ... }:
      {
        system.stateVersion = lib.mkDefault "26.11";
        programs.nh.enable = lib.mkDefault true;
        programs.git.enable = lib.mkDefault true;
        environment.systemPackages = with pkgs; [
          gitui
          inputs.home-manager.packages.${pkgs.stdenv.hostPlatform.system}.home-manager
          inputs.disko.packages.${pkgs.stdenv.hostPlatform.system}.disko
        ];
        environment.etc.nixos-setup.source = lib.mkDefault ../.;
        fonts = {
          fontconfig.useEmbeddedBitmaps = true;
          fontDir.enable = true;
          enableDefaultPackages = true;
          packages = lib.mkAfter (
            with pkgs;
            [
              _0xproto
              mononoki
              hack-font
              profont
              departure-mono
              terminus_font
              fira-code
              fira-mono
              nerd-fonts.symbols-only
            ]
          );
        };
      };

    homeManager = {
      home.stateVersion = lib.mkDefault "26.11";
    };
  };

  den.aspects.standalone-home.homeManager =
    { pkgs, ... }:
    {
      nix.package = pkgs.nix;
    };
}
