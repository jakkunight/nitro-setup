let
  package = "bigblue-terminal-styled";
in
{
  perSystem =
    { pkgs, lib, ... }:
    let
      plainPlus = pkgs.fetchurl {
        url = "https://raw.githubusercontent.com/ryanoasis/nerd-fonts/v3.5.0/src/unpatched-fonts/BigBlueTerminal/BigBlue_TerminalPlus.ttf";
        hash = "sha256-pTwpl4ET2DwvAWmBSnWcbvFO32plH4a7ZlkinGKWVec=";
      };
      plain437 = pkgs.fetchurl {
        url = "https://raw.githubusercontent.com/ryanoasis/nerd-fonts/v3.5.0/src/unpatched-fonts/BigBlueTerminal/BigBlue_Terminal_437TT.ttf";
        hash = "sha256-S++2CrgjvvVuwzLtosZ2QInOCZjnAoQrU8QCGQltAM8=";
      };
    in
    {
      packages.${package} = pkgs.stdenvNoCC.mkDerivation {
        pname = package;
        version = "3.5.0";

        src = ./.;
        dontUnpack = true;
        dontBuild = true;

        nativeBuildInputs = [ pkgs.fontforge ];

        installPhase = ''
          runHook preInstall
          export HOME=$TMPDIR
          mkdir -p $out/share/fonts/truetype/bigblue-terminal
          export BIGBLUE_OUT=$out/share/fonts/truetype/bigblue-terminal
          export BIGBLUE_INPUTS="${plainPlus} ${plain437}"
          fontforge -lang=py -script ${./generate.py}
          test "$(find $BIGBLUE_OUT -name '*.ttf' | wc -l)" -eq 8
          runHook postInstall
        '';

        meta = {
          description = "BigBlue Terminal with synthesized Bold, Italic and Bold Italic variants";
          homepage = "https://github.com/ryanoasis/nerd-fonts/tree/master/src/unpatched-fonts/BigBlueTerminal";
          license = lib.licenses.cc-by-sa-40;
          platforms = lib.platforms.all;
        };
      };
    };
}
