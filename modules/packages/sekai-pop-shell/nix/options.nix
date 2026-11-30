{ lib }:

# Options shared by the NixOS and Home Manager modules. Keeping them in one
# place means the two modules accept the same configuration vocabulary.
{
  enable = lib.mkOption {
    type = lib.types.bool;
    default = false;
    description = "Install and configure SekaiPop.";
  };

  hyprland.enable = lib.mkOption {
    type = lib.types.bool;
    default = true;
    description = ''
      Install the static part of the bundled Hyprland Lua configuration into
      ~/.config/hypr. Files the shell or the user rewrite (sekaipop_overrides.lua,
      monitors.lua, workspaces.lua and custom/*.lua) are deliberately not shipped
      and stay writable.
    '';
  };

  withTests = lib.mkOption {
    type = lib.types.bool;
    default = false;
    description = "Include sekaipop/tests/ in the installed shell payload.";
  };

  rebuildShaders = lib.mkOption {
    type = lib.types.bool;
    default = false;
    description = ''
      Rebuild the .qsb shader files at build time with the qsb from this flake's
      Qt. The shipped shaders were built with Qt 6.12; leave this off when your
      nixpkgs Qt is 6.12 or newer.
    '';
  };

  desktopLayer = lib.mkOption {
    type = lib.types.bool;
    default = true;
    description = ''
      Include the desktop-support packages (portals, XWayland, GVfs, icon theme,
      keyring, etc.). Turn off if another desktop layer already provides them.
    '';
  };

  fileManager = lib.mkOption {
    type = lib.types.enum [ "dolphin" "thunar" "none" ];
    default = "dolphin";
    description = "File manager to include for the shell's Files actions.";
  };

  features = {
    theming = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "matugen, GTK/Qt/KDE theme tools, xrdb, dconf.";
    };
    music = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "cava visualizer and EasyEffects equalizer.";
    };
    screenshots = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "grim, slurp, swappy, OCR, recording and hyprpicker.";
    };
    clipboard = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "cliphist and wtype.";
    };
    nightLight = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "hyprsunset, brightnessctl and ddcutil.";
    };
    dialogs = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "zenity and Kitty terminal.";
    };
    networkButtons = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "plasma-nm, kde-cli-tools and blueman for the Advanced buttons.";
    };
    mediaKeys = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "playerctl for the media keys.";
    };
    sounds = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "libcanberra and a freedesktop sound theme.";
    };
    voiceRecognition = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Song recognition (songrec, python aubio).";
    };
    videoWallpaper = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "mpvpaper for video wallpapers.";
    };
    displays = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "nwg-displays for the Displays settings page.";
    };
    idle = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "hypridle for lock/dim/sleep.";
    };
    discordVoice = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "nodejs and pnpm for building the Vencord companion plugin.";
    };
  };

  pipewire = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = ''
        Enable the PipeWire services (pipewire, pipewire-pulse and wireplumber)
        via NixOS. With the Home Manager module alone, enable them in your own
        configuration instead.
      '';
    };
  };

  fonts = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Install the fonts SekaiPop expects.";
    };
    googleSansFlex = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = ''
        Package Google Sans Flex from end-4/google-sans-flex, the font the
        original installer fetches into ~/.local/share/fonts.
      '';
    };
  };

  stylix = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = ''
        Bridge Stylix into SekaiPop. When both this and `stylix.enable` are
        true, SekaiPop's "custom" theme is driven by `stylix.base16Scheme`: a
        five-colour palette is written to
        `$XDG_STATE_HOME/sekaipop/custom-palette` and the theme id to
        `$XDG_STATE_HOME/sekaipop/theme` (`custom`). Stylix must be imported
        and enabled in the same configuration (NixOS or Home Manager).

        This is opt-in: with it off nothing about the existing behaviour
        changes. See STYLIX.md for the palette mapping and the targets that
        SekaiPop and Stylix each own.
      '';
    };

    paletteSlots = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ "base00" "base01" "base0D" "base0B" "base05" ];
      example = [ "base00" "base01" "base0C" "base0D" "base0B" ];
      description = ''
        Exactly five keys of `config.lib.stylix.colors` that make up the
        five colours SekaiPop's PaletteMath.js expects. The default is
        dark background, alternate background, blue, green, foreground:
        PaletteMath derives the border from the darkest colour, A from the
        most vivid one and B from the most distinct vivid one. The order
        only affects how the five swatches are shown in the Palette tool.
      '';
    };

    manageState = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = ''
        Declaratively write `custom-palette` and `theme` into SekaiPop's
        state directory. Turn off to manage those files yourself (for
        example with a per-user template that also sets dark / darker).
      '';
    };

    manageSettings = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = ''
        Write `$XDG_CONFIG_HOME/sekaipop/settings.json` declaratively with
        `stylix.settings`. Enabling this takes ownership of that file from
        Home Manager; add any of your own settings to `stylix.settings` or
        set this to false and manage the file yourself.
      '';
    };

    settings = lib.mkOption {
      type = lib.types.attrs;
      default = {
        # SekaiPop's system-theme.sh would overwrite Stylix's GTK/Qt/KDE
        # colours and its app-fonts.sh would overwrite Stylix's fonts.
        systemTheme.sync = false;
        appFonts.ui = "";
        appFonts.uiSize = 0;
        appFonts.mono = "";
        appFonts.monoSize = 0;
        # Everything else stays with SekaiPop, which now wears a palette
        # derived from the same base16 scheme as Stylix.
        appTheme.foot = false;
        appTheme.vscode = false;
        appTheme.fish = false;
        appTheme.prompt = false;
        appTheme.launcher = false;
        appTheme.hyprland = true;
      };
      description = ''
        Settings written to `~/.config/sekaipop/settings.json` when
        `stylix.manageSettings` is true. Keys are SekaiPop's flat
        SettingsService keys, optionally nested for readability. The
        default disables SekaiPop's GTK/Qt/KDE and app-font writers so
        Stylix owns those targets.
      '';
    };

    qtPlatformTheme = lib.mkOption {
      type = lib.types.nullOr (lib.types.enum [ "kde" "qt5ct" "qt6ct" ]);
      default = "qt6ct";
      description = ''
        Value for `QT_QPA_PLATFORMTHEME` when the bridge is on. SekaiPop's
        bundled Hyprland config and session variables normally set `kde`,
        while Stylix's Qt target configures qt5ct/qt6ct + Kvantum. Set to
        null to keep the SekaiPop default, or "kde" if you prefer KDE
        integration (then disable `stylix.targets.qt`).
      '';
    };

    manageHyprEnv = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = ''
        Write `~/.config/hypr/custom/env.lua` to set
        `QT_QPA_PLATFORMTHEME` after the bundled `hyprland/env.lua`, which
        otherwise wins for apps launched by Hyprland.
      '';
    };
  };

  extraPackages = lib.mkOption {
    type = lib.types.listOf lib.types.package;
    default = [ ];
    description = "Extra packages to add to the SekaiPop environment.";
  };

  extraSessionVariables = lib.mkOption {
    type = lib.types.attrsOf lib.types.str;
    default = { };
    description = ''
      Extra session variables. Use this to override the defaults, e.g.
      XDG_CURRENT_DESKTOP = "HYPR" or QT_QPA_PLATFORMTHEME = "qt6ct".
    '';
  };
}
