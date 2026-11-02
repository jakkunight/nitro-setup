let
  user = "manechka";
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
          "networkmanager"
          "input"
        ];
        uid = 1003;
        initialPassword = user;
      };
    };
}
