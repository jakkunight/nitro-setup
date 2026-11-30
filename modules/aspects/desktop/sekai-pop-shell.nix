{ inputs, ... }:
{
  den.aspects.sekai-pop-shell = {
    nixos = {
      imports = [ inputs.sekai-pop-shell.nixosModules.default ];
      services.sekaipop = {
        enable = true;
        # jakku's Home Manager config is managed by Den itself, so the
        # SekaiPop NixOS module must not wire up a second HM config. The
        # homeManager side below is imported into jakku's home explicitly.
        user = "jakku";
        manageHome = false;
        # nitro already runs NetworkManager/Bluetooth and tlp.pd; SekaiPop's
        # power-profiles-daemon would conflict with tlp.pd over D-Bus.
        systemServices = false;
        # The hyprland aspect already enables xdg-desktop-portal with the
        # Hyprland (input-pinned) and GTK backends. SekaiPop would add a second
        # copy of both, and the two Hyprland portal packages ship the same
        # systemd user unit, which collides in the user-units build.
        portals = false;
        # Stylix owns this host's fonts (see den.aspects.stylix-standalone-hm).
        # SekaiPop's own font set (Noto, JetBrains Mono, Google Sans Flex, ...)
        # would shadow the Stylix family in fontconfig, so don't install it.
        fonts.enable = false;
        # Match the Qt platform theme already selected on this host instead of
        # SekaiPop's "kde" default, which conflicts with qt.nix.
        extraSessionVariables = {
          QT_QPA_PLATFORMTHEME = "qt5ct";
        };
      };
      # systemServices = false also disables UPower, but SekaiPop's
      # BatterySource / BatteryAlertService need org.freedesktop.UPower --
      # `qs -c sekaipop log` reports "Could not start UPower" without it.
      # UPower does not conflict with tlp.pd (only power-profiles-daemon does).
      services.upower.enable = true;
    };
    homeManager = {
      imports = [ inputs.sekai-pop-shell.homeManagerModules.default ];
      services.sekaipop = {
        enable = true;
        # The declarative Hyprland config (den.aspects.sekaipop-hyprland)
        # owns ~/.config/hypr/hyprland.lua. Letting the package also link its
        # recursive ~/config/hypr tree would collide with Home Manager's file.
        hyprland.enable = false;
        # SekaiPop's HM module adds its fonts to home.packages; Stylix is the
        # font source for this user, so keep the shell from installing a second
        # family. Its app-font service is left at the system default (empty
        # appFonts.* in settings.json), so it won't overwrite Stylix's choice.
        fonts.enable = false;
        # Keep the user session in sync with the NixOS-side Qt platform theme.
        extraSessionVariables = {
          QT_QPA_PLATFORMTHEME = "qt5ct";
        };
      };
    };
  };
}
