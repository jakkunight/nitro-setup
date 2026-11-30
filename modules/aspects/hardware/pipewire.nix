let
  feature = "pipewire";
in
{ den, ... }:
{
  den.aspects.${feature}.nixos =
    { pkgs, ... }:
    {
      security.rtkit.enable = true;
      services.pipewire = {
        enable = true;
        audio.enable = true;
        wireplumber = {
          enable = true;
          package = pkgs.wireplumber;
        };
        pulse.enable = true;
        # JACK is not enabled; use pkgs.pipewire.jack (pw-jack) if needed.
        alsa.enable = true;
        alsa.support32Bit = true;
        # For low-latency
        # extraConfig.pipewire."92-low-latency" = {
        #   "context.properties" = {
        #     "default.clock.rate" = 48000;
        #     "default.clock.quantum" = 32;
        #     "default.clock.min-quantum" = 32;
        #     "default.clock.max-quantum" = 32;
        #   };
        # };
      };
      environment.systemPackages = with pkgs; [
        bluez5
        alsa-utils
        pwvucontrol
        alsa-firmware
        sof-firmware
        alsa-scarlett-gui
        helvum
        wiremix
      ];
    };

}
