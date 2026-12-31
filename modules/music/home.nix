{
  config,
  lib,
  pkgs,
  ...
}: let
  inherit (lib) mkEnableOption mkIf;
  cfg = config.my.music;

  # yabridge 5.1.1 breaks with Wine >= 9.22: plugin windows render but ignore
  # mouse input. nixpkgs builds yabridge against `wineWow64Packages.yabridge`
  # (Wine 9.21), so use the same Wine for the prefix and installers.
  # See https://github.com/robbert-vdh/yabridge/issues/409
  # and https://github.com/robbert-vdh/yabridge/issues/382.
  pluginsWine = pkgs.wineWow64Packages.yabridge;
  pluginsPrefix = "${config.home.homeDirectory}/.local/share/wineprefixes/audio-plugins";
in {
  options.my.music = {
    enable = mkEnableOption "music";
  };

  config = mkIf cfg.enable {
    home.packages = [
      pkgs.unstable.bitwig-studio
      pkgs.yabridge
      pkgs.yabridgectl
      pkgs.winetricks
      pluginsWine

      # Install other Windows plugin installers manually, e.g.:
      #   audio-wine ~/Downloads/SomePluginInstaller.exe
      # If a plugin GUI freezes when showing tooltips, enable
      # "Hide Wine version from applications" in the Staging tab of:
      #   audio-wine winecfg
      # If a GUI does not redraw, try installing DXVK through winetricks.
      (pkgs.writeShellApplication {
        name = "audio-wine";
        runtimeInputs = [pluginsWine];
        text = ''
          export WINEPREFIX="${pluginsPrefix}"
          exec wine "$@"
        '';
      })

      (pkgs.writeShellApplication {
        name = "audio-yabridgectl";
        runtimeInputs = [pkgs.yabridgectl];
        text = ''
          export WINEPREFIX="${pluginsPrefix}"
          exec yabridgectl "$@"
        '';
      })

      (pkgs.writeShellApplication {
        name = "install-arturia-software-center";
        runtimeInputs = [pluginsWine];
        text = ''
          export WINEPREFIX="${pluginsPrefix}"
          exec wine "${pkgs.arturia-software-center-installer}/share/arturia-software-center-installer/Arturia_Software_Center.exe"
        '';
      })
    ];
  };
}
