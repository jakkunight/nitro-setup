let
  user = "jakku";
in
{ den, ... }:
{
  den.aspects."${user}-os".nixos =
    { pkgs, ... }:
    {
      imports =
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
            core
            gaming
            libvirt
            andescada
            asciinema
            obs-studio-nvidia
            podman
            wireshark
            multimedia-production
            devenv
            scarlett2-firmware
            nmap
            gparted
            ntfs3g
            exfat-progs
            nemo
            anydesk
            handy
            wtype
            opencode
            openspec
            ventoy
          ];

      environment.systemPackages = with pkgs; [
        pi-coding-agent
        portaudio
        typstPackages.mmdr
        typstPackages.oxdraw
        markless
        rustscan
        netscanner
        netscan
        droidcam
        # Patched termusic
        # (termusic.overrideAttrs (old: {
        #   patches = (old.patches or [ ]) ++ [
        #     (pkgs.fetchpatch {
        #       # Fetch the patch at a specific commit.
        #       url = "https://github.com/tramhao/termusic/commit/bce481621dc628043351f2d69489251f2959491d.patch";
        #       hash = "sha256-TEC0dK9LTZCgop8YQNLb0iG4veTPtOyE/vMKWK7kFcs=";
        #     })
        #   ];
        # }))
      ];

      environment.sessionVariables = {
        EDITOR = "hx";
      };

      nix.settings = {
        trusted-users = [ "${user}" ];
      };
      home-manager.backupFileExtension = "bak";
    };
}
