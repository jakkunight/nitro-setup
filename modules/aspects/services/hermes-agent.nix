let
  feature = "hermes-agent";
in
{
  inputs,
  den,
  ...
}:
{
  den.aspects.${feature}.homeManager =
    { pkgs, ... }:
    {
      imports = [
        inputs.hermes-agent.homeManagerModules.default
      ];

      programs.hermes-agent.enable = true;

      services.hermes-agent = {
        enable = true;
        gateway.enable = true;
        # Decrypted by sops-nix on the host; never embed bot credentials in Nix.
        environmentFiles = [ "/run/secrets/hermes-telegram-env" ];
        extraDependencyGroups = [
          "messaging"
          "matrix"
          "voice"
        ];
        extraPackages = with pkgs; [
          python314Packages.ddgs
          python314Packages.sounddevice
          python314Packages.numpy
          portaudio
        ];
        settings = {
          agent = {
            disabled_toolsets = [
              "code_execution"
            ];
          };
          model = {
            default = "Qwen4-35B-A3B-micro-IsValorum";
            provider = "custom";
            base_url = "http://localhost:3399/v1";
            api_key = "1234...";
          };
          display = {
            compact = true;
            personality = "kawaii";
          };
          memory = {
            memory_enabled = true;
            user_profile_enabled = true;
          };
        };
      };
    };
}
