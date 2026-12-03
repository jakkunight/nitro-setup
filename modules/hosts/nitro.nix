{
  self,
  lib,
  inputs,
  den,
  ...
}:
{
  den.hosts.x86_64-linux.nitro.users = {
    jakku = {
      classes = [ "user" ];
    };
    manechka = {
      classes = [ "user" ];
    };
  };

  den.aspects.nitro = {
    nixos =
      { pkgs, ... }:
      {
        imports =
          (
            with den.aspects;
            map
              (
                a:
                if builtins.isAttrs a && a ? nixos then
                  (
                    let
                      v = a.nixos;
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
                intel-cpu
                disk
                bluetooth
                networking
                dns-over-tls
                nvidia-gpu
                nvidia-prime
                pipewire
                slow_network
                boot-tuning
                yorha-grub
                latest-kernel
                locale
                tlp
                # vmware
                zram
                kanagawa-theme
                haveged
                silent-sddm
                # SekaiPop supplies the shell; keep the base compositor support
                # that nightmare-desktop used to bring (programs.hyprland with
                # UWSM/xwayland/cachix, plus the NVIDIA graphics bits).
                # hyprland
                # hyprland-nvidia
                nightmare-desktop
                sshd
                wireguard-nitro-server
                tailscale
                # wireguard-client
                # remote-deploy-client
              ]
          )
          ++ [
            (import ../_lib/disko-simple-no-swap.nix { inherit inputs; } {
              device = lib.mkDefault "/dev/nvme0n1";
              deviceName = "nitro";
            })
          ];

        nix.settings.experimental-features = lib.mkDefault [
          "nix-command"
          "flakes"
        ];

        environment.systemPackages = with pkgs; [
          gparted
          helix
          yazi
          btop-cuda
          zellij
          # zellijPlugins.zjstatus
          # zellijPlugins.zjframes
        ];
      };
  };

  # Host-qualified user aspect: SekaiPop and its declarative Hyprland config
  # reach only jakku@nitro. Den composes this qualified aspect with the bare
  # den.aspects.jakku for both the host user and the standalone home bound to
  # nitro. The offline installer includes den.aspects.nitro but not this
  # qualified aspect, and germain/ballade/sophie are untouched.
  den.aspects."jakku@nitro" = {
    includes = [
      # den.aspects.sekai-pop-shell
      # den.aspects.sekaipop-hyprland
      # den.aspects.sekaipop-stylix-palette
      # den.aspects."zen-browser"
    ];

    homeManager = {
      # Zen Browser is jakku@nitro's default browser. The twilight package
      # ships zen-twilight.desktop (Exec=zen-twilight --name zen-twilight %U).
      xdg.mimeApps.defaultApplications = {
        "x-scheme-handler/http" = "zen-twilight.desktop";
        "x-scheme-handler/https" = "zen-twilight.desktop";
        "text/html" = "zen-twilight.desktop";
      };

      # Keep Zen's profile in the same base16 palette as the rest of jakku's
      # themed apps. This is just Stylix's Zen target (no nightmare-desktop).
      stylix.targets.zen-browser.profileNames = [ "default" ];
    };
  };

  den.hosts.x86_64-linux.nitro-offline-installer.users.jakku = {
    classes = [ "user" ];
  };

  den.aspects.nitro-offline-installer = {
    includes = [ den.aspects.nitro ];
    nixos = import ../_lib/offline-installer.nix { inherit inputs self lib; } {
      name = "nitro";
    };
  };
}
