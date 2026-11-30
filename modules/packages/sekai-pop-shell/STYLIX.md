# SekaiPop + Stylix

[Stylix](https://github.com/nix-community/stylix) is a theming framework for
NixOS / Home Manager. SekaiPop already has its own colour system, so instead
of replacing it, this flake **bridges** Stylix's base16 palette into
SekaiPop's built-in `custom` theme:

```
stylix.base16Scheme  →  config.lib.stylix.colors  →  5 × #rrggbb  →  ThemeService.qml "custom"
```

SekaiPop then derives its full role set (`border`, `A`, `B`, `deep`, …) with its
own `PaletteMath.js`, exactly as it does for a palette applied in the Palette
tool. Nothing changes unless you opt in with
`services.sekaipop.stylix.enable = true` (default `false`).

The flake pins Stylix as an input and makes it follow the same `nixpkgs` as
everything else; the input is passed to both modules, so no extra imports of
this flake's code are needed.

## Minimal NixOS example

```nix
# flake.nix of your system
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    sekaipop.url = "github:Blapples/SekaiPop";
    sekaipop.inputs.nixpkgs.follows = "nixpkgs";
    stylix.url = "github:nix-community/stylix";
    stylix.inputs.nixpkgs.follows = "nixpkgs"; # optional, recommended
  };

  outputs = { self, nixpkgs, sekaipop, stylix, ... }:
    nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        stylix.nixosModules.default
        sekaipop.nixosModules.default
        {
          stylix.enable = true;
          # An attrset works; a YAML path from pkgs.base16-schemes does too.
          stylix.base16Scheme = {
            base00 = "1d2021"; base01 = "3c3836"; base02 = "504945";
            base03 = "665c54"; base04 = "bdae93"; base05 = "d5c4a1";
            base06 = "ebdbb2"; base07 = "fbf1c7"; base08 = "fb4934";
            base09 = "fe8019"; base0A = "fabd2f"; base0B = "b8bb26";
            base0C = "8ec07c"; base0D = "83a598"; base0E = "d3869b";
            base0F = "d65d0e";
          };

          services.sekaipop = {
            enable = true;
            user = "jakku";
            stylix.enable = true;
          };

          system.stateVersion = "25.11";
        }
      ];
    };
}
```

`stylix.base16Scheme` can also be a path, e.g.
`"${pkgs.base16-schemes}/share/themes/gruvbox-dark-hard.yaml"`. If you omit it,
Stylix generates a scheme from `stylix.image`; the bridge works with that too
as long as Stylix has produced a scheme.

## Home Manager only

```nix
{ inputs, ... }:
{
  imports = [
    inputs.stylix.homeModules.default
    inputs.sekaipop.homeManagerModules.default
  ];

  stylix.enable = true;
  stylix.base16Scheme = "${inputs.nixpkgs.legacyPackages.x86_64-linux.base16-schemes}/share/themes/gruvbox-dark-hard.yaml";

  services.sekaipop = {
    enable = true;
    stylix.enable = true;
  };
}
```

## Options

All under `services.sekaipop.stylix`:

| Option | Default | Purpose |
|---|---|---|
| `enable` | `false` | Turn the bridge on (requires `stylix.enable = true`) |
| `paletteSlots` | `[ "base00" "base01" "base0D" "base0B" "base05" ]` | The five `config.lib.stylix.colors` keys fed to SekaiPop |
| `manageState` | `true` | Write `custom-palette`, `theme` and `dark` declaratively |
| `manageSettings` | `true` | Write `~/.config/sekaipop/settings.json` from `settings` |
| `settings` | see below | Flat (or nested) SekaiPop settings written to that file |
| `qtPlatformTheme` | `"qt6ct"` | `QT_QPA_PLATFORMTHEME` override; `null` keeps SekaiPop's `kde` |
| `manageHyprEnv` | `true` | Override `QT_QPA_PLATFORMTHEME` in `hypr/custom/env.lua` |

`settings` defaults to:

```nix
{
  systemTheme.sync = false;   # Stylix owns GTK/Qt/KDE colours
  appFonts.ui = ""; appFonts.uiSize = 0;
  appFonts.mono = ""; appFonts.monoSize = 0;  # Stylix owns fonts
  appTheme.foot = false; appTheme.vscode = false; appTheme.fish = false;
  appTheme.prompt = false; appTheme.launcher = false;
  appTheme.hyprland = true;   # SekaiPop owns window borders
}
```

## base16 → SekaiPop mapping

SekaiPop accepts **exactly five** comma-separated `#rrggbb` colours in
`$XDG_STATE_HOME/sekaipop/custom-palette`; this is validated by
`sekaipop/scripts/state/theme-state.sh save-custom`. The file is written with
the default `paletteSlots` as:

```
<base00>,<base01>,<base0D>,<base0B>,<base05>
```

| Slot | base16 key | Typical colour | What it influences |
|---|---|---|---|
| 1 | `base00` | background | The darkest colour; `PaletteMath.toShell` derives the shell's `border` / `deep` / `hardware` family from its hue |
| 2 | `base01` | alternate background | A second dark tone for the palette's lightness spread |
| 3 | `base0D` | blue | A vivid accent competing for `A` |
| 4 | `base0B` | green | A vivid accent competing for `B` |
| 5 | `base05` | foreground | A light, mostly neutral tone; source of pale tints |

`PaletteMath.toShell` does **not** use the position of a colour to pick a role:
it takes the darkest colour for `border`, the most vivid for `A`, and the most
distinct vivid colour for `B`. For many dark schemes the green (`base0B`) wins
`A` and the blue (`base0D`) wins `B`; swap the slots in `paletteSlots`, or use
`stylix.override`, if you want a different result. `base0C` (cyan) is a good
substitute for `base05` when you want a third hue in the strip.

Alongside the palette file, `theme` is written as `custom`, so a restart comes
up in the bridged theme. `dark` is also written from `stylix.polarity`
(`"light"` → `off`, anything else → `on`) so SekaiPop's first-run dark-mode sync
does not flip the system colour scheme away from Stylix's. The generated
`settings.json` sets `systemTheme.sync = false` so SekaiPop's
`system-theme.sh` cannot overwrite Stylix's GTK/Qt/KDE colours.

## Who owns what

| Target | Owner with the bridge on | How a conflict is avoided |
|---|---|---|
| GTK 3/4 | Stylix (`stylix.targets.gtk`) | `systemTheme.sync = false` stops `system-theme.sh` |
| Qt (qt5ct/qt6ct + Kvantum) | Stylix (`stylix.targets.qt`) | `systemTheme.sync = false`, `QT_QPA_PLATFORMTHEME = "qt6ct"` in the session and in `hypr/custom/env.lua` |
| KDE / Plasma apps | Stylix (`stylix.targets.kde`) | `systemTheme.sync = false` |
| Fonts (fontconfig, app fonts) | Stylix | `appFonts.ui*`/`appFonts.mono*` cleared so `app-fonts.sh` does not write dconf/kdeglobals/qt*ct |
| kitty, foot, VS Code, fish, prompt, fuzzel/rofi | SekaiPop (`appTheme.*`) | Stylix's matching targets are turned **off** with `lib.mkDefault`; the apps still get the base16-derived colours from SekaiPop |
| Hyprland borders | SekaiPop (`appTheme.hyprland`) | `stylix.targets.hyprland.enable` defaults to false; the same base16 palette drives the borders |
| Discord CSS | SekaiPop (`discord-theme.sh`) | Stylix's `vencord` / `vesktop` / `nixcord` targets default to off |
| Wallpaper, per-monitor themes, matugen | SekaiPop | Stylix's wallpaper targets are off with `hyprland`; set `stylix.image = null` unless you want both |

Every Stylix target listed as "off" uses `lib.mkDefault`, so you can still set
`stylix.targets.<name>.enable = true` explicitly. Do that only if you also
disable the corresponding SekaiPop writer.

### Qt caveat

SekaiPop's bundled `hypr/hyprland/env.lua` exports `QT_QPA_PLATFORMTHEME=kde`,
which wins for apps launched from Hyprland even if the session environment says
otherwise. With the bridge on, `~/.config/hypr/custom/env.lua` is written to
re-export the value after it (`qt6ct` by default), matching Stylix's Qt target.
If you prefer KDE integration, set
`services.sekaipop.stylix.qtPlatformTheme = "kde"` (or `null` to keep the stock
value) and disable `stylix.targets.qt`.

## Caveats and things needing your input

- **`manageSettings` takes ownership of `settings.json`.** SekaiPop treats it
  as user-editable and rewrites it from its Settings panel. With Home Manager
  managing it, those edits are restored on the next switch. Add your own keys
  to `services.sekaipop.stylix.settings`, or set `manageSettings = false` and
  keep the file yourself with the flags above turned off.
- **The theme picker can still change themes at runtime.** `custom-palette` and
  `theme` are store symlinks when `manageState` is true; picking another theme
  replaces them at runtime and the next `home-manager switch` restores the
  Stylix palette. Set `manageState = false` if you want to choose themes by
  hand while still using the bridge once.
- **kitty's writer is hook-driven and Discord's CSS writer is unconditional**
  (`ThemeService.discordSync` is a QML property, not a settings key). They
  cannot be switched off from `settings.json`; that is why Stylix's targets for
  them are disabled instead. If you want Stylix to own those apps, remove the
  kitty hook (`qs -c sekaipop ipc call apptheme revert kitty`) and stop the
  Discord writer before enabling the Stylix targets.
- **Light/dark mode is still SekaiPop's.** `stylix.polarity` themes GTK/Qt/KDE;
  the shell's `dark`/`darker` state files remain its own. If you want them in
  step, pick the matching mode in SekaiPop's Settings panel.
- **No source files were changed.** The bridge is entirely declarative: the
  shell tree, scripts and themes in `sekaipop/` stay exactly as shipped.

## Validation

`nix flake check` includes a `stylix` check that evaluates a NixOS machine with
Stylix enabled and a literal base16 scheme, then asserts that:

- `custom-palette` matches `^#[0-9a-fA-F]{6}(,#[0-9a-fA-F]{6}){4}$`,
- `theme` is `custom`,
- `settings.json` contains `systemTheme.sync = false`, and
- SekaiPop-owned Stylix targets (e.g. kitty) are off.

With the test scheme above the generated file is:

```
#1d2021,#3c3836,#83a598,#b8bb26,#d5c4a1
```
