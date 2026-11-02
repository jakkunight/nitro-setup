let
  feature = "wireguard-nitro-server";
in
{ den, ... }:
{
  den.aspects.${feature}.nixos =
    { config, lib, ... }:
    {
      imports = [
        den.aspects.wireguard-secrets.nixos
      ];

      sops.secrets.nitro_server_wireguard_private_key = {
        sopsFile = ../../secrets/wireguard-nitro-server.yaml;
        key = "private_key";
        mode = "0400";
      };

      sops.secrets.nitro_server_wireguard_preshared_key = {
        sopsFile = ../../secrets/wireguard-nitro-server.yaml;
        key = "preshared_key";
        mode = "0400";
      };

      networking.wireguard.interfaces.wg0 = {
        ips = [ "10.45.0.1/24" ];
        listenPort = 51820;
        privateKeyFile = config.sops.secrets.nitro_server_wireguard_private_key.path;

        peers = [
          {
            publicKey = "8o/ySzQ6sC5KCGh412au4aTEb0xst+ZSQCmNd/7MNz0=";
            presharedKeyFile = config.sops.secrets.nitro_server_wireguard_preshared_key.path;
            allowedIPs = [ "10.45.0.2/32" ];
          }
        ];
      };

      networking.firewall.allowedUDPPorts = [ 51820 ];

      boot.kernel.sysctl."net.ipv4.ip_forward" = lib.mkDefault 1;

      networking.nat = {
        enable = true;
        internalInterfaces = [ "wg0" ];
      };
    };
}
