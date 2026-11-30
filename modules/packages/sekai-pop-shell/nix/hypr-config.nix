{ lib, stdenv }:

# The Hyprland Lua config, minus the files that must stay writable at runtime.
#
#   sekaipop_overrides.lua  rewritten by Settings / Game Mode / theme / region picker
#   monitors.lua            generated per machine, never shipped
#   workspaces.lua          written by nwg-displays / Settings
#   custom/*.lua            the user's own overrides, never overwritten
#
# Home Manager links the rest into ~/.config/hypr; those files are static.
stdenv.mkDerivation {
  pname = "sekaipop-hypr-config";
  version = "1.0.0";

  src = lib.cleanSourceWith {
    src = ../hypr;
    filter = path: type:
      let name = baseNameOf path;
      in name != "sekaipop_overrides.lua"
        && name != "monitors.lua"
        && name != "workspaces.lua"
        && name != "custom"
        && name != "README.md";
  };

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall
    mkdir -p "$out"
    cp -a . "$out/"
    runHook postInstall
  '';

  meta = with lib; {
    description = "Static Hyprland Lua config for SekaiPop";
    platforms = platforms.linux;
  };
}
