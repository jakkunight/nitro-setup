# Vendored base16 schemes

Copied verbatim from `pkgs.base16-schemes` (`share/themes/*.yaml` in nixpkgs).

Stylix reads `stylix.base16Scheme` during evaluation. Pointing that option at
`"${pkgs.base16-schemes}/share/themes/<name>.yaml"` makes evaluation realise
(build) that derivation — evaluation then depends on a store path being valid,
which is impure and makes `nix flake check --no-build` fail on a store where it
was not built yet (`error: path '/nix/store/…-base16-schemes-….drv' is not
valid`). Keeping the YAML inside the flake source keeps evaluation pure while
producing byte-identical colours.

Keep these files in sync with upstream if you upgrade nixpkgs.
