{ self, nixpkgs, home-manager, stylix, ... }:
{ config, lib, pkgs, ... }:

let
  cfg = config.services.sekaipop;
  deps = import ./dependencies.nix { inherit lib pkgs cfg self; };

  # Stylix bridge (opt-in). `stylix` is passed in from the flake so the module
  # can rely on Stylix's options/config being present when requested.
  stylixActive = cfg.stylix.enable && (config.stylix.enable or false);
  palette = import ./stylix-palette.nix { inherit lib config; };

  # SettingsService stores flat keys ("systemTheme.sync"), but a nested
  # attrset is easier to read and override, so flatten before writing JSON.
  flattenSettings = prefix: attrs:
    lib.concatLists (lib.mapAttrsToList (key: value:
      if lib.isAttrs value && !(lib.isList value)
      then flattenSettings (prefix + key + ".") value
      else [ { name = prefix + key; inherit value; } ]) attrs);
  settingsJson = builtins.toJSON (builtins.listToAttrs (flattenSettings "" cfg.stylix.settings)) + "\n";

  shell = self.packages.${pkgs.system}.sekaipop.override {
    inherit (cfg) withTests rebuildShaders;
  };
  hyprConfig = self.packages.${pkgs.system}.hypr-config;

  hyprConfigFiles = if cfg.hyprland.enable then {
    hypr = {
      source = hyprConfig;
      recursive = true;
    };
  } else { };

  keepFiles = if cfg.hyprland.enable then {
    ".config/hypr/custom/.keep".text = "";
  } else { };
in
{
  options.services.sekaipop = import ./options.nix { inherit lib; };

  config = lib.mkIf cfg.enable (lib.mkMerge [
    {
      # Home Manager has no fonts.fonts option: font packages in home.packages
      # are enough for fontconfig to pick them up for this user.
      home.packages = deps.packages ++ deps.fonts;
      home.sessionVariables = deps.sessionVariables;

      # The whole shell directory is copied verbatim: QML resolves everything
      # relative to Quickshell.shellDir. Recursive configFile links every file
      # individually and leaves the directory itself writable.
      xdg.configFile = {
        sekaipop = {
          target = "quickshell/sekaipop";
          source = shell;
          recursive = true;
        };
      } // hyprConfigFiles;

      # Runtime files must not be store symlinks. The shell creates scale.json,
      # plugins and idle.conf here itself; make sure the directories exist.
      home.file = {
        ".config/sekaipop/.keep".text = "";
        ".config/sekaipop/plugins/.keep".text = "";
      } // keepFiles;
    }

    (lib.mkIf cfg.stylix.enable {
      assertions = [
        {
          assertion = config.stylix.enable or false;
          message = ''
            services.sekaipop.stylix.enable = true needs Stylix imported and
            enabled in this configuration (stylix.enable = true), with a
            base16 scheme set through stylix.base16Scheme (or an image to
            generate one from).
          '';
        }
      ];

      # ThemeService boots `custom` from these two state files. It validates
      # custom-palette as five comma-separated '#rrggbb' colours, and only
      # accepts the id "custom" once that file has been read.
      xdg.stateFile = lib.mkIf cfg.stylix.manageState {
        "sekaipop/custom-palette" = { text = palette.csv + "\n"; };
        "sekaipop/theme" = { text = "custom\n"; };
        # A first run otherwise starts dark and flips GNOME's colour scheme.
        # Follow Stylix's polarity so the shell and GTK/Qt/KDE agree at boot.
        "sekaipop/dark" = {
          text = (if (config.stylix.polarity or "dark") == "light" then "off\n" else "on\n");
        };
      };

      xdg.configFile = lib.mkMerge [
        (lib.mkIf cfg.stylix.manageSettings {
          "sekaipop/settings.json" = { text = settingsJson; };
        })
        # hyprland/env.lua is a static store file and sets
        # QT_QPA_PLATFORMTHEME=kde; custom/env.lua is loaded right after it.
        (lib.mkIf (cfg.stylix.manageHyprEnv && cfg.hyprland.enable && cfg.stylix.qtPlatformTheme != null) {
          "hypr/custom/env.lua" = {
            text = ''hl.env("QT_QPA_PLATFORMTHEME", "${cfg.stylix.qtPlatformTheme}")\n'';
          };
        })
      ];

      # SekaiPop owns these apps (using the base16-derived custom palette), so
      # Stylix must not write them a second time. mkDefault keeps an explicit
      # `stylix.targets.<name>.enable = true` from the user in charge.
      stylix.targets = lib.mkIf stylixActive {
        kitty.enable = lib.mkDefault false;
        foot.enable = lib.mkDefault false;
        vscode.enable = lib.mkDefault false;
        fish.enable = lib.mkDefault false;
        fuzzel.enable = lib.mkDefault false;
        rofi.enable = lib.mkDefault false;
        hyprland.enable = lib.mkDefault false;
        vencord.enable = lib.mkDefault false;
        vesktop.enable = lib.mkDefault false;
        nixcord.enable = lib.mkDefault false;
      };
    })
  ]);
}
