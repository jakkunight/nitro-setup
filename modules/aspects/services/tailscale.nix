let
  feature = "tailscale";
in
{ den, ... }:
{
  den.aspects.${feature}.nixos = _: {
    services.tailscale = {
      enable = true;
      openFirewall = true;
      useRoutingFeatures = "both";
      extraSetFlags = [
        "--advertise-exit-node"
        "--advertise-routes=10.45.0.0/24"
        "--ssh"
      ];
    };

    networking.firewall.trustedInterfaces = [ "tailscale0" ];
  };
}
