let
  feature = "gparted";
in
{ den, ... }:
{
  den.aspects.${feature}.nixos =
    { pkgs, ... }:
    {
      boot.supportedFilesystems = [
        "exfat"
        "btrfs"
        "ntfs"
        "xfs"
      ];
      environment.systemPackages = with pkgs; [
        exfatprogs
        btrfs-progs
        ntfsprogs
        xfsprogs
        smartmontools
        gptfdisk
        gparted
      ];
    };
}
