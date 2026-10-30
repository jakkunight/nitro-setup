let
  feature = "sshd";
in
{ den, ... }:
{
  den.aspects.${feature}.nixos = _: {
    services.sshd = {
      enable = true;
    };
  };
}
