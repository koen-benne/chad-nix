{
  config,
  pkgs,
  lib,
  sys,
  ...
}: let
  inherit (lib) mkIf;
  cfg = sys.my.gaming;
in {
  config = mkIf cfg.enable {
    # my.hytale-launcher.enable = true;

    home.packages = with pkgs; [
      # unstable.lutris # openldap test suite flaky, see nixpkgs issue
      # MC shit
      unstable.vintagestory

      (prismlauncher.override {
        # Add binary required by some mod
        additionalPrograms = [ ffmpeg ];

        # Change Java runtimes available to Prism Launcher
        jdks = [
          graalvmPackages.graalvm-ce
          (zulu8.override { gtkSupport = false; })
          zulu17
          zulu
        ];
      })
    ];
  };
}
