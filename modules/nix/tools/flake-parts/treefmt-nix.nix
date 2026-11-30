{ inputs, ... }:
{
  imports = [
    inputs.treefmt-nix.flakeModule
  ];

  perSystem = _: {
    treefmt.settings.excludes = [
      # Vendored standalone flake; its own JS/MD sources are not repo style.
      "modules/packages/sekai-pop-shell/**"
    ];
    treefmt.programs = {
      deno.enable = true;
      nixfmt.enable = true;
    };
  };
}
