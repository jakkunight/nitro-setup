{ lib, stdenv, fetchgit }:

# The font the Arch installer clones into ~/.local/share/fonts, packaged so it
# lives in the Nix store instead. Upstream has no releases: pin the commit.
stdenv.mkDerivation {
  pname = "google-sans-flex";
  version = "unstable-251aa5a";

  src = fetchgit {
    url = "https://github.com/end-4/google-sans-flex";
    rev = "251aa5abd30496368f634e54ce2a508fe5a2fdfa";
    hash = "sha256-HMAS0L/Tsqyl1xI16cyIzg9LEb6Dyq91JY4wqFQV9Vs=";
    fetchSubmodules = true;
  };

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall
    mkdir -p "$out/share/fonts/truetype/google-sans-flex"
    cp "$src"/*.ttf "$out/share/fonts/truetype/google-sans-flex/"
    runHook postInstall
  '';

  meta = with lib; {
    description = "Google Sans Flex variable font used by SekaiPop";
    license = licenses.ofl;
    platforms = platforms.all;
  };
}
