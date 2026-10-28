let
  feature = "tokyonight-theme";
  wallpaper = "wanderer-scaramouche-aranaras-wallpaper.jpg";
  # wallpaper = "";
  # wallpaper = "AthenaOS-wallpaper.png";
  # The upstream Cascadia Code release bundles NF/PL variants; drop them so only
  # the plain families are installed.
  cascadiaCode =
    pkgs:
    pkgs.cascadia-code.overrideAttrs (old: {
      postInstall = (old.postInstall or "") + ''
        find $out/share/fonts -type f \( -name '*NF-*' -o -name '*PL-*' \) -delete
      '';
    });
in
{
  inputs,
  self,
  den,
  ...
}:
{
  den.aspects.${feature} = {
    nixos =
      {
        pkgs,
        config,
        ...
      }:
      {
        imports =
          with den.aspects;
          map
            (
              a:
              if builtins.isAttrs a && a ? nixos then
                (
                  let
                    v = a.nixos;
                  in
                  if builtins.isAttrs v && v ? __contentValues then
                    { imports = map (d: d.value) v.__contentValues; }
                  else
                    v
                )
              else if builtins.isAttrs a && a ? provides then
                { }
              else
                a
            )
            [
              stylix
              tokyo-night-terminal-dark
            ];

        console = {
          font = "${pkgs.terminus_font}/share/consolefonts/ter-u18b.psf.gz";
          useXkbConfig = true; # use xkb.options in tty.
        };

        stylix = {
          polarity = "dark";
          image = "${
            self.packages.${pkgs.stdenv.hostPlatform.system}.wanderer-wallpapers
          }/share/wallpapers/${wallpaper}";
          fonts = {
            serif = {
              package = cascadiaCode pkgs;
              name = "Cascadia Code";
              # package = inputs.genshin-font.packages.${pkgs.stdenv.hostPlatform.system}.default;
              # name = "GenshinImpact";
            };

            sansSerif = config.stylix.fonts.serif;

            monospace = {
              package = cascadiaCode pkgs;
              name = "Cascadia Code";
            };

            emoji = {
              package = pkgs.noto-fonts-color-emoji;
              name = "Noto Color Emoji";
            };
            sizes = {
              applications = 12;
              terminal = 14;
              desktop = 14;
              popups = 12;
            };
          };
          cursor = {
            package = pkgs.afterglow-cursors-recolored;
            name = "Afterglow-Recolored-Dracula-Cyan";
            size = 32;
          };
          icons = {
            enable = true;
            package = pkgs.kanagawa-icon-theme;
            dark = "Kanagawa";
            light = "Kanagawa";
          };
          opacity = {
            applications = 0.95;
            terminal = 0.95;
            desktop = 0.90;
            popups = 0.85;
          };
        };
      };
    homeManager =
      {
        pkgs,
        config,
        ...
      }:
      {
        imports =
          with den.aspects;
          map
            (
              a:
              if builtins.isAttrs a && a ? homeManager then
                (
                  let
                    v = a.homeManager;
                  in
                  if builtins.isAttrs v && v ? __contentValues then
                    { imports = map (d: d.value) v.__contentValues; }
                  else
                    v
                )
              else if builtins.isAttrs a && a ? provides then
                { }
              else
                a
            )
            [
              tokyo-night-terminal-dark
            ];
        stylix = {
          polarity = "dark";
          image = "${
            self.packages.${pkgs.stdenv.hostPlatform.system}.wanderer-wallpapers
          }/share/wallpapers/${wallpaper}";
          fonts = {
            serif = {
              # package = inputs.genshin-font.packages.${pkgs.stdenv.hostPlatform.system}.default;
              # name = "GenshinImpact";
              package = cascadiaCode pkgs;
              name = "Cascadia Code";
            };

            sansSerif = config.stylix.fonts.serif;

            monospace = {
              package = cascadiaCode pkgs;
              name = "Cascadia Code";
            };

            emoji = {
              package = pkgs.noto-fonts-color-emoji;
              name = "Noto Color Emoji";
            };
            sizes = {
              applications = 12;
              terminal = 14;
              desktop = 14;
              popups = 12;
            };
          };
          cursor = {
            package = pkgs.afterglow-cursors-recolored;
            name = "Afterglow-Recolored-Dracula-Cyan";
            size = 32;
          };
          icons = {
            enable = true;
            package = pkgs.kanagawa-icon-theme;
            dark = "Kanagawa";
            light = "Kanagawa";
          };
          opacity = {
            applications = 0.85;
            terminal = 0.85;
            desktop = 0.85;
            popups = 0.85;
          };
        };
      };
  };

}
