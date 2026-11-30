{ lib
, stdenv
, bash
, qt6
, withTests ? false
, rebuildShaders ? false
}:

let
  version = lib.trim (builtins.readFile ../sekaipop/VERSION);
in
stdenv.mkDerivation (finalAttrs: {
  pname = "sekaipop-shell";
  inherit version;

  # The shell is not compiled: this derivation only stages the QML tree.
  # Tests are left out by default, exactly like install.sh does.
  src = lib.cleanSourceWith {
    src = ../sekaipop;
    filter = path: type:
      let name = baseNameOf path;
      in withTests || name != "tests";
  };

  nativeBuildInputs = [ bash ] ++ lib.optional rebuildShaders qt6.qtshadertools;

  dontConfigure = true;
  dontBuild = true;
  # qsb comes from Qt; this is a data payload, not a Qt application to wrap.
  dontWrapQtApps = true;

  installPhase = ''
    runHook preInstall
    mkdir -p "$out"
    cp -a . "$out/"
  '' + lib.optionalString rebuildShaders ''
    # The shipped .qsb files were built with Qt 6.12. When rebuilding for a
    # different Qt, regenerate them with the qsb from this flake's nixpkgs.
    (
      cd "$out/shaders"
      for src in *.vert *.frag; do
        qsb --qt6 -o "$src.qsb" "$src"
      done
    )
    # The visualizer shaders have their own target list (see
    # shaders/visualizer/build.sh); four of them have no source and are kept.
    (
      cd "$out/shaders/visualizer"
      for name in tide ribbons scope pulse; do
        [ -f "$name.frag" ] || continue
        qsb --glsl "100 es,120,150,300 es" --hlsl 50 --msl 12 \
          -o "$name.frag.qsb" "$name.frag"
      done
    )
  '' + ''
    runHook postInstall
  '';

  meta = with lib; {
    description = "SekaiPop Quickshell configuration payload";
    platforms = platforms.linux;
  };
})
