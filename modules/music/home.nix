{
  config,
  lib,
  pkgs,
  ...
}: let
  inherit (lib) mkEnableOption mkIf;
  cfg = config.my.music;
in {
  options.my.music = {
    enable = mkEnableOption "music";
  };
  config = mkIf cfg.enable {
    programs.music = {
      home.package = with pkgs; [
        bitwig-studio
      ];
    };
  };
}

