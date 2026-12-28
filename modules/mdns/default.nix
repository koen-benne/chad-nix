{
  config,
  lib,
  pkgs,
  ...
}: let
  inherit (lib) mkIf mkEnableOption;
  cfg = config.my.mdns;
in {
  options.my.mdns = {
    enable = mkEnableOption "mdns";
  };

  config = mkIf cfg.enable {
    services.avahi = {
      enable = true;
      nssmdns4 = true;
      settings = {
        server.use-ipv4 = true;
        publish = {
          disable-publishing = lib.mkDefault false;
          publish-addresses = true;
          publish-workstation = true;
        };
      };
    };
  };
}
