let
  user = "jakku";
in
{ den, ... }:
{
  den.aspects."${user}-home".homeManager = {
    imports =
      with den.aspects;
      map
        (
          a:
          if builtins.isAttrs a && a ? homeManager then
            (
              let
                v = a.homeManager;
              in
              if builtins.isAttrs v && v ? __contentValues then
                { imports = map (d: d.value) v.__contentValues; }
              else
                v
            )
          else if builtins.isAttrs a && a ? provides then
            { }
          else
            a
        )
        [
          devenv
          core
          kanagawa-theme
          zed
          gaming
          # Host-specific desktop layers (nightmare-desktop, swaync and
          # SekaiPop) are scoped to jakku@nitro only, through the qualified
          # aspect in hosts/nitro.nix -- not in this shared jakku aspect.
          nightmare-desktop
          kde
          libreoffice
          nightmare-helix
          brave
          asciinema
          audacity
          kdenlive
          krita
          gimp
          terminal-gadgets
          wanderer-fastfetch
          obs-studio-nvidia
          opencode
          llama-cpp
          hermes-agent
          openspec
          ventoy
        ];
    home = {
      stateVersion = "26.11";
      uid = 1000;
    };
  };
}
