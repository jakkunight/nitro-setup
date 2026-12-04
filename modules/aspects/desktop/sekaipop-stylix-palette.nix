let
  feature = "sekaipop-stylix-palette";
in
{
  den.aspects.${feature}.homeManager =
    { config, lib, ... }:
    let
      # Stylix installs this exact JSON as ~/.config/stylix/palette.json. Reading
      # its store source (when already present) means SekaiPop is fed precisely
      # the file Stylix wrote, not a separately declared copy of the scheme. The
      # fallback is the pure `config.lib.stylix.colors.withHashtag` value from
      # which that JSON is generated, so a fresh eval on a machine that has not
      # built the palette file yet still produces identical colours (no impure
      # dependency on a built store path).
      paletteFile = config.xdg.configFile."stylix/palette.json" or null;
      paletteSource = if paletteFile == null then null else paletteFile.source or null;
      palette =
        if paletteSource != null && builtins.pathExists paletteSource then
          builtins.fromJSON (builtins.readFile paletteSource)
        else
          config.lib.stylix.colors.withHashtag;

      # Base16 -> SekaiPop mapping.
      #
      # SekaiPop takes exactly five colours and PaletteMath.toShell() assigns
      # roles by colour maths, NOT by slot position:
      #   border/deep/hardware <- the DARKEST colour's hue
      #   A (accent 1)         <- the most VIVID colour
      #   B (accent 2)         <- the most vivid colour furthest from A
      #   pale tints           <- blends of A/B with white
      #
      # The package bridge's default [base00 base01 base0D base0B base05] puts
      # a muted green (base0B) up against the light cream foreground (base05);
      # for Kanagawa the cream wins "B" and the second accent becomes a washed
      # #ddd8b9 instead of a real hue. We keep the dark/light frame and replace
      # that green with base0F (Kanagawa's pink):
      #   base00, base01  two dark tones -> navy border + deep/hardware family
      #   base0D          blue, the most vivid -> A
      #   base0F          pink, vivid and far from blue -> B (distinct accent)
      #   base05          light foreground -> keeps the five-stop lightness spread
      # Result for the current palette: border #2b2b3b, A #7e9cd8, B #d27e99.
      slots = [
        "base00"
        "base01"
        "base0D"
        "base0F"
        "base05"
      ];

      hex =
        key:
        let
          raw = palette.${key} or (throw "sekaipop: Stylix palette has no colour named '${key}'");
          cleaned = lib.toLower (lib.removePrefix "#" (toString raw));
        in
        if builtins.match "[0-9a-f]{6}" cleaned == null then
          throw "sekaipop: Stylix palette colour '${key}' ('${cleaned}') is not six-digit hex"
        else
          "#" + cleaned;

      csv = lib.concatStringsSep "," (map hex slots);

      # Follow Stylix's polarity so SekaiPop's first-run sync does not flip the
      # system colour scheme away from it.
      dark = if (config.stylix.polarity or "dark") == "light" then "off" else "on";
    in
    {
      # These are state files, not config: the shell may overwrite them when
      # the user picks a theme/palette in its UI; the next rebuild restores the
      # Stylix-derived defaults. settings.json is deliberately NOT managed here
      # (it stays a real, user-writable file), and no Stylix target is disabled.
      xdg.stateFile = {
        "sekaipop/custom-palette" = {
          text = csv + "\n";
        };
        "sekaipop/theme" = {
          text = "custom\n";
        };
        "sekaipop/dark" = {
          text = dark + "\n";
        };
      };
    };
}
