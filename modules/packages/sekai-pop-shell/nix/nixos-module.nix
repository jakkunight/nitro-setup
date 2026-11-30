{ self, nixpkgs, home-manager, stylix, homeManagerModule, ... }:
{ config, lib, pkgs, ... }:

let
  cfg = config.services.sekaipop;
  deps = import ./dependencies.nix { inherit lib pkgs cfg self; };

  # The NixOS side handles system daemons and packages; the user side gets the
  # shell config, its fonts and the PipeWire user services.
  homeManagerConfig = if cfg.manageHome && cfg.user != null then {
    # Keep imports independent of config: a config-dependent name inside
    # `imports` makes the module system recurse.
    sharedModules = [ homeManagerModule ];
    users.${cfg.user} = {
      home = {
        username = lib.mkDefault cfg.user;
        homeDirectory = lib.mkDefault "/home/${cfg.user}";
        # Override if your config was bootstrapped on a different NixOS release.
        stateVersion = lib.mkDefault "25.11";
      };
      services.sekaipop = {
        enable = true;
        hyprland.enable = cfg.hyprland.enable;
        withTests = cfg.withTests;
        rebuildShaders = cfg.rebuildShaders;
        desktopLayer = cfg.desktopLayer;
        fileManager = cfg.fileManager;
        features = cfg.features;
        fonts = cfg.fonts;
        pipewire = cfg.pipewire;
        extraPackages = [ ];
        extraSessionVariables = cfg.extraSessionVariables;
        stylix = cfg.stylix;
      };
    };
  } else { };
in
{
  imports = [ home-manager.nixosModules.home-manager ];

  options.services.sekaipop = (import ./options.nix { inherit lib; }) // {
    user = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = ''
        User whose Home Manager configuration receives the shell and Hyprland
        config. Set this when manageHome is true.
      '';
    };
    manageHome = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = ''
        Configure the user's shell and Hyprland files through Home Manager.
        Disable to set up services.sekaipop in Home Manager yourself.
      '';
    };
    systemServices = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = ''
        Enable NetworkManager, Bluetooth, upower and power-profiles-daemon.
        SekaiPop's UI drives these; disable if your system already provides them.
      '';
    };
    portals = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enable xdg-desktop-portal with the Hyprland and GTK backends.";
    };
  };

  config = lib.mkIf cfg.enable ({
    environment.systemPackages = deps.packages;
    fonts.packages = deps.fonts;
    environment.sessionVariables = deps.sessionVariables;

    networking.networkmanager.enable = lib.mkDefault cfg.systemServices;
    hardware.bluetooth.enable = lib.mkDefault cfg.systemServices;
    services.upower.enable = lib.mkDefault cfg.systemServices;
    services.power-profiles-daemon.enable = lib.mkDefault cfg.systemServices;

    services.pipewire.enable = lib.mkDefault cfg.pipewire.enable;
    services.pipewire.pulse.enable = lib.mkDefault cfg.pipewire.enable;
    services.pipewire.wireplumber.enable = lib.mkDefault cfg.pipewire.enable;

    xdg.portal.enable = lib.mkDefault cfg.portals;
    xdg.portal.extraPortals = if cfg.portals then [
      pkgs.xdg-desktop-portal-hyprland
      pkgs.xdg-desktop-portal-gtk
    ] else [ ];

    home-manager = homeManagerConfig;
  });
}
