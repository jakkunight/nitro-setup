{ lib, pkgs, cfg, self }:

# Central list of the Arch packages from install-deps.sh, translated to
# nixpkgs attribute names. Both modules consume the same lists.
let
  # Some nixpkgs aliases throw instead of returning null (e.g. aubio). tryEval
  # keeps an unavailable feature from breaking evaluation of the whole flake.
  safe = path:
    let
      result = builtins.tryEval (lib.attrByPath (lib.splitString "." path) null pkgs);
    in
    if result.success then result.value else null;

  pick = paths: lib.concatMap (path: lib.optionals (safe path != null) [ (safe path) ]) paths;

  feature = enabled: paths: {
    inherit enabled;
    packages = pick paths;
  };

  core = pick [
    "quickshell"
    "dbus"
    "polkit"
    "mesa"
    "pipewire"
    "wireplumber"
    "networkmanager"
    "bluez"
    "upower"
    "power-profiles-daemon"
    "libnotify"
    # wl-copy/wl-paste already come from wl-clipboard-rs (helix aspect).
    # Keeping both would collide on the zsh completions in buildEnv.
    "jq"
    "curl"
    "git"
    "xdg-utils"
    "xdg-user-dirs"
    "fontconfig"
    "python3"
    "python3Packages.numpy"
    "qt6.qtbase"
    "qt6.qtdeclarative"
    "qt6.qtmultimedia"
    "qt6.qt5compat"
    "qt6.qtsvg"
    "qt6.qtimageformats"
    "qt6.qtwayland"
    "qt6.qtshadertools"
  ];

  features = lib.concatMap (f: lib.optionals f.enabled f.packages) [
    (feature cfg.features.theming [ "matugen" "adw-gtk3" "dconf" "glib" "xorg.xrdb" "plasma-integration" ])
    (feature cfg.features.music [ "cava" "easyeffects" ])
    (feature cfg.features.screenshots [ "grim" "slurp" "swappy" "tesseract4" "tesseract4.tessdata" "imagemagick" "wf-recorder" "ffmpeg" "hyprpicker" ])
    (feature cfg.features.clipboard [ "cliphist" "wtype" ])
    (feature cfg.features.nightLight [ "hyprsunset" "brightnessctl" "ddcutil" ])
    (feature cfg.features.dialogs [ "zenity" "kitty" ])
    (feature cfg.features.networkButtons [ "kdePackages.plasma-nm" "kdePackages.kde-cli-tools" "blueman" ])
    (feature cfg.features.mediaKeys [ "playerctl" ])
    (feature cfg.features.sounds [ "libcanberra" "sound-theme-freedesktop" ])
    (feature cfg.features.voiceRecognition [ "songrec" "python3Packages.aubio-ledfx" ])
    (feature cfg.features.videoWallpaper [ "mpvpaper" ])
    (feature cfg.features.displays [ "nwg-displays" ])
    (feature cfg.features.idle [ "hypridle" ])
    (feature cfg.features.discordVoice [ "nodejs" "pnpm" ])
  ];

  desktop = if cfg.desktopLayer then pick ([
    "xwayland"
    "xdg-desktop-portal"
    "xdg-desktop-portal-hyprland"
    "xdg-desktop-portal-gtk"
    "gvfs"
    "adwaita-icon-theme"
    "gnome-keyring"
    "libsecret"
    "qt6ct"
    "plasma-integration"
  ] ++ {
    dolphin = [ "kdePackages.dolphin" ];
    thunar = [ "thunar" ];
    none = [ ];
  }.${cfg.fileManager}) else [ ];

  fontPackages = if cfg.fonts.enable then
    pick [
      "noto-fonts"
      "noto-fonts-cjk-sans"
      "noto-fonts-cjk-serif"
      "noto-fonts-emoji"
      "material-symbols"
      "jetbrains-mono"
    ]
    ++ lib.optionals cfg.fonts.googleSansFlex
      [ (self.packages.${pkgs.system}.google-sans-flex or null) ]
  else [ ];

  # Stylix's Qt target configures qt5ct/qt6ct + Kvantum, so the session's
  # platform theme has to follow it instead of SekaiPop's KDE default. An
  # explicit extraSessionVariables entry still wins over both.
  stylixSessionVariables = lib.optionalAttrs (cfg.stylix.enable && cfg.stylix.qtPlatformTheme != null) {
    QT_QPA_PLATFORMTHEME = cfg.stylix.qtPlatformTheme;
  };

  sessionVariables = {
    QT_QPA_PLATFORM = "wayland;xcb";
    QT_QPA_PLATFORMTHEME = "kde";
    ELECTRON_OZONE_PLATFORM_HINT = "auto";
    XDG_MENU_PREFIX = "plasma-";
    XDG_CURRENT_DESKTOP = "Hyprland";
    qsConfig = "sekaipop";
  } // stylixSessionVariables // cfg.extraSessionVariables;
in
{
  packages = core ++ features ++ desktop ++ cfg.extraPackages;
  fonts = lib.filter (p: p != null) fontPackages;
  inherit sessionVariables;
}
