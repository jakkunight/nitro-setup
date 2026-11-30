# SekaiPop on NixOS / Home Manager

This flake is a Nix-native alternative to the Arch `install.sh` / `install-deps.sh`
scripts. It does not run them: the shell tree and the static Hyprland config are
copied from the Nix store, and the dependencies, fonts, environment and services
are declared as NixOS / Home Manager options.

The existing `install.sh`, `install-deps.sh`, `devenv.nix` and friends are left
untouched. **Stylix support is optional** (`services.sekaipop.stylix.enable`,
default `false`); see [STYLIX.md](STYLIX.md) for the base16 → palette bridge and
the targets each system owns.

## Flake layout

| Output | What it is |
|---|---|
| `packages.<system>.sekaipop` | `sekaipop/` staged verbatim as a data payload (`tests/` left out by default) |
| `packages.<system>.hypr-config` | `hypr/` minus the files that must stay writable |
| `packages.<system>.google-sans-flex` | the Google Sans Flex font the Arch installer fetches from GitHub |
| `nixosModules.default` | system packages, env, fonts, services, portals, and (optionally) the user's Home Manager config |
| `homeManagerModules.default` | user packages, shell config, Hyprland config, env, font packages |
| `devShells.<system>.default` | Quickshell + Qt + `qsb` + jq/Python/Node/pnpm for working on the rice |

Inputs: `nixpkgs` (`nixos-unstable`), `home-manager` and `stylix` (both following
that same `nixpkgs`). All are pinned in `flake.lock`. Import Stylix's module in
your own configuration only if you want to use the bridge; importing this flake
alone does not enable Stylix.

## NixOS module (recommended)

```nix
# flake.nix of your system
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    sekaipop.url = "github:Blapples/SekaiPop";
    sekaipop.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = { self, nixpkgs, sekaipop, ... }: {
    nixosConfigurations.myhost = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        sekaipop.nixosModules.default
        {
          services.sekaipop = {
            enable = true;
            user = "jakku";       # whose ~/.config gets the rice
          };

          system.stateVersion = "25.11";
        }
      ];
    };
  };
}
```

`nixosModules.default` imports Home Manager's NixOS module and configures the
named user automatically (`home.username`, `home.homeDirectory` and
`home.stateVersion` get defaults, override them in that user's config if needed).
Set `manageHome = false` if you import `homeManagerModules.default` yourself and
only want the system-level part from this module.

Log in on the plain **Hyprland** session (not "uwsm"). The bundled
`hypr/hyprland.lua` starts `qs -c sekaipop`, hypridle, EasyEffects and the
session env itself.

## Home Manager module only

Use this on a non-NixOS machine with Home Manager, or when another NixOS module
already handles the system services and portals.

```nix
# ~/.config/home-manager/home.nix
{ inputs, ... }:
{
  imports = [ inputs.sekaipop.homeManagerModules.default ];

  home.username = "jakku";
  home.homeDirectory = "/home/jakku";
  home.stateVersion = "25.11";

  services.sekaipop.enable = true;
}
```

With this module alone, enable PipeWire and your system services in your own
NixOS configuration — `services.sekaipop.pipewire.enable` is applied by the
NixOS module, not by the Home Manager module (Home Manager's `services.pipewire`
option only manages config drop-ins, not the daemon services).

## Options

All options live under `services.sekaipop`. The shared ones work in both modules:

| Option | Default | Purpose |
|---|---|---|
| `enable` | `false` | Turn the module on |
| `hyprland.enable` | `true` | Install the static `hypr/` config into `~/.config/hypr` |
| `withTests` | `false` | Include `sekaipop/tests/` in the installed shell |
| `rebuildShaders` | `false` | Rebuild `.qsb` files at build time with this flake's `qsb` |
| `desktopLayer` | `true` | Portals, XWayland, GVfs, icon theme, keyring, Qt/KDE theming helpers |
| `fileManager` | `"dolphin"` | `"dolphin"`, `"thunar"` or `"none"` |
| `features.*` | see below | Feature toggles, mirroring the Arch installer's groups |
| `fonts.enable` | `true` | Install Noto, Material Symbols, JetBrains Mono and Google Sans Flex |
| `fonts.googleSansFlex` | `true` | Package Google Sans Flex from `end-4/google-sans-flex` |
| `pipewire.enable` | `true` | NixOS side only: enable pipewire / pipewire-pulse / wireplumber |
| `extraPackages` | `[ ]` | Extra packages for the shell environment |
| `extraSessionVariables` | `{ }` | Extra or overriding session variables |
| `stylix.*` | `enable = false` | Optional Stylix bridge; see [STYLIX.md](STYLIX.md) |

`features` (all booleans): `theming` (true), `music` (true), `screenshots`
(true), `clipboard` (true), `nightLight` (true), `dialogs` (true),
`networkButtons` (true), `mediaKeys` (true), `sounds` (true), `idle` (true),
`voiceRecognition` (false), `videoWallpaper` (false), `displays` (false),
`discordVoice` (false).

NixOS-only options:

| Option | Default | Purpose |
|---|---|---|
| `user` | `null` | User whose Home Manager config receives the shell |
| `manageHome` | `true` | Let this module configure that user through Home Manager |
| `systemServices` | `true` | NetworkManager, Bluetooth, upower, power-profiles-daemon |
| `portals` | `true` | `xdg-desktop-portal` with the Hyprland and GTK backends |

Example with the optional groups and a different Qt theme:

```nix
services.sekaipop = {
  enable = true;
  user = "jakku";
  withTests = true;
  features = {
    videoWallpaper = true;
    voiceRecognition = true;
    discordVoice = true;
  };
  fileManager = "thunar";
  extraSessionVariables = {
    XDG_CURRENT_DESKTOP = "HYPR";
    QT_QPA_PLATFORMTHEME = "qt6ct";
  };
};
```

## Stylix

With `services.sekaipop.stylix.enable = true` (and Stylix enabled in the same
configuration), SekaiPop's `custom` theme is generated from
`stylix.base16Scheme`: five comma-separated hex colours are written to
`$XDG_STATE_HOME/sekaipop/custom-palette` and `theme` is set to `custom`. The
bridge also hands GTK/Qt/KDE theming and app fonts to Stylix and keeps
SekaiPop's own writers for kitty, terminals, borders and Discord. See
[STYLIX.md](STYLIX.md) for a complete example, the mapping table, the target
ownership table and the caveats.

## Files written into the home directory

| Path | How |
|---|---|
| `~/.config/quickshell/sekaipop` | recursive symlinks into the `sekaipop` store path |
| `~/.config/hypr/{hyprland.lua,hyprland/,hypridle.conf}` | recursive symlinks into the `hypr-config` store path |
| `~/.config/sekaipop`, `~/.config/sekaipop/plugins` | real, writable directories (runtime state, plugins, `idle.conf`) |
| `~/.config/hypr/custom` | real, empty directory for your own overrides |
| `~/.local/state/sekaipop`, `~/.cache/sekaipop` | created by the shell at runtime, never in the store |
| `~/.local/state/sekaipop/{custom-palette,theme,dark}` | Home Manager `xdg.stateFile` when the Stylix bridge is on (override with `stylix.manageState = false`) |
| `~/.config/sekaipop/settings.json` | Home Manager `xdg.configFile` when `stylix.manageSettings = true` |
| `~/.config/hypr/custom/env.lua` | Home Manager when `stylix.manageHyprEnv = true`, to set the Qt platform theme |

`sekaipop_overrides.lua`, `monitors.lua`, `workspaces.lua` and `custom/*.lua`
are deliberately **not** installed: they are rewritten at runtime (Settings,
Game Mode, theme, region picker, nwg-displays) or belong to you. `hyprland.lua`
loads all of them optionally, so their absence is fine. If you want the shipped
defaults, copy them out of this repository into `~/.config/hypr` after enabling
the module.

## Shaders and Qt

The shipped `.qsb` files were built with Qt 6.12, and this flake currently pins
a nixpkgs with Qt 6.12, so `rebuildShaders` is off by default. If you override
`nixpkgs` with an older Qt, set:

```nix
services.sekaipop.rebuildShaders = true;
```

That regenerates the top-level shaders with `qsb --qt6` and the visualizer
shaders with the explicit target list from `shaders/visualizer/build.sh`. Shader
sources without a `.qsb` (aurora, dots, mirror, ring) are kept as shipped.

## Fonts and services caveats

- Material Symbols Rounded, Noto (incl. CJK and emoji) and JetBrains Mono are
  packaged by nixpkgs. **JetBrains Mono Nerd** specifically is not: add your
  preferred Nerd font to `extraPackages` if the shell's font pickers need it.
- Google Sans Flex is fetched at derivation build time from
  `github:end-4/google-sans-flex` and pinned in `nix/google-sans-flex.nix`.
- SekaiPop is its own polkit agent and notification daemon. Do not enable
  another one (`hyprpolkitagent`, `polkit-gnome`, `mako`, `dunst`, `swaync`).
- GPU drivers are deliberately not touched; install them in your NixOS config.
- The NixOS module enables the system daemons with `mkDefault`, so setting them
  explicitly elsewhere in your config wins.

## Development

```bash
nix develop            # dev shell with Quickshell, Qt, qsb, jq, Python, Node, pnpm
nix flake check        # evaluates packages, checks and the NixOS module (incl. the Stylix state check)
nix build .#sekaipop
```

The pre-existing `devenv.nix` / `.envrc` workflow is independent of this flake
and was left as-is.
