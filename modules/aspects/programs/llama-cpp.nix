let
  feature = "llama-cpp";
in
{ inputs, den, ... }:
{
  den.aspects.${feature} = {
    nixos =
      { pkgs, ... }:
      {
        nixpkgs.config.allowUnfree = true;
        environment.systemPackages = with pkgs; [
          (inputs.llama-cpp.packages.${pkgs.stdenv.hostPlatform.system}.cuda)
          # llama-cpp-cuda
          llmfit
        ];
        # services = {
        #   llama-cpp = {
        #     enable = true;
        #     package = (pkgs.llama-cpp.override { cudaSupport = true; });
        #     settings = {
        #       ctx-size = 262144;
        #     };
        #   };
        # };
      };
    homeManager =
      {
        pkgs,
        config,
        lib,
        ...
      }:
      let
        # llamaCpp = inputs.llama-cpp.packages.${pkgs.stdenv.hostPlatform.system}.cuda;
        modelsPresetFile = "${config.home.homeDirectory}/.models/models.ini";
      in
      {
        nixpkgs.config.allowUnfree = true;
        home.packages = with pkgs; [
          # llamaCpp
          (inputs.llama-cpp.packages.${pkgs.stdenv.hostPlatform.system}.cuda)
          # llama-cpp-cuda
          llmfit
        ];

        systemd.user.services.llama-cpp = {
          Unit = {
            Description = "llama.cpp HTTP server";
            After = [ "default.target" ];
          };
          Install.WantedBy = [ "default.target" ];
          Service = {
            ExecStart = lib.escapeShellArgs [
              # (lib.getExe' llamaCpp "llama-server")
              (lib.getExe' (inputs.llama-cpp.packages.${pkgs.stdenv.hostPlatform.system}.cuda) "llama-server")
              "--host"
              "localhost"
              "--port"
              "3399"
              "--api-key"
              "1234..."
              "--models-preset"
              modelsPresetFile
              "--models-autoload"
              "--models-max"
              "1"
            ];
            WorkingDirectory = config.home.homeDirectory;
            Restart = "on-failure";
            RestartSec = 5;
          };
        };
      };
  };
}
