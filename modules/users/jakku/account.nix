let
  user = "jakku";
in
{ den, ... }:
{
  den.aspects."${user}-account".nixos =
    { pkgs, ... }:
    {
      users.groups.${user} = { };
      users.users.${user} = {
        group = user;
        isNormalUser = true;
        useDefaultShell = false;
        shell = pkgs.zsh;
        extraGroups = [
          "wheel"
          "networkmanager"
          "input"
          "libvirtd"
          "podman"
          "wireshark"
          "jackaudio"
          "audio"
        ];
        uid = 1000;
        linger = true;
        initialPassword = user;
      };
    };
}
