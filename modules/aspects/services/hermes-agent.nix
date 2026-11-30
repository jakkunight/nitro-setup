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
          model = {
            default = "Qwen3.6-35B-A3B-IsValorum";
            provider = "llamacpp";
            base_url = "http://127.0.0.1:3399/v1";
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
