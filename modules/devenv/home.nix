{
  config,
  lib,
  pkgs,
  ...
}: let
  inherit (lib) mkEnableOption mkIf mkMerge;
  devenvPkg = pkgs.unstable.devenv;
  cfg = config.my.devenv;
in {
  options.my.devenv = {
    enable = mkEnableOption "devenv";
  };

  config = mkIf cfg.enable (mkMerge [
    {
      home.packages = [devenvPkg];
    }
    (mkIf config.my.fish.enable {
      programs.fish.interactiveShellInit = ''
        ${lib.getExe devenvPkg} hook fish | source
      '';
    })
    (mkIf config.my.zsh.enable {
      programs.zsh.initContent = ''
        eval "$(${lib.getExe devenvPkg} hook zsh)"
      '';
    })
  ]);
}
