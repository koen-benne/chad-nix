{
  pkgs,
  inputs,
  lib,
  config,
  ...
}: let
  inherit (lib) mkEnableOption mkIf;
  cfg = config.my.zen-browser;
in {
  imports = [
    inputs.zen-browser.homeModules.beta
  ];

  options.my.zen-browser = {
    enable = mkEnableOption "zen-browser";
  };

  config = mkIf cfg.enable {
    # Required for home-manager's Firefox/Zen module to work properly
    # This forces the legacy profile system that home-manager expects
    home.sessionVariables.MOZ_LEGACY_PROFILES = "1";

    xdg.mimeApps = let
      associations = builtins.listToAttrs (map (name: {
          inherit name;
          value = let
            zen-browser = config.programs.zen-browser.package;
          in "${zen-browser.pname}.desktop";
        }) [
          "application/x-extension-shtml"
          "application/x-extension-xhtml"
          "application/x-extension-html"
          "application/x-extension-xht"
          "application/x-extension-htm"
          "x-scheme-handler/unknown"
          "x-scheme-handler/mailto"
          "x-scheme-handler/chrome"
          "x-scheme-handler/about"
          "x-scheme-handler/https"
          "x-scheme-handler/http"
          "application/xhtml+xml"
          "application/json"
          "text/html"
        ]);
    in {
      associations.added = associations;
      defaultApplications = associations;
    };

    programs.zen-browser = {
      enable = true;
      policies = let
        mkLockedAttrs = builtins.mapAttrs (_: value: {
          Value = value;
          Status = "locked";
        });

        mkPluginUrl = id: "https://addons.mozilla.org/firefox/downloads/latest/${id}/latest.xpi";

        mkExtensionEntry = {
          id,
          pinned ? false,
        }: let
          base = {
            install_url = mkPluginUrl id;
            installation_mode = "force_installed";
          };
        in
          if pinned
          then base // {default_area = "navbar";}
          else base;

        mkExtensionSettings = builtins.mapAttrs (_: entry:
          if builtins.isAttrs entry
          then entry
          else mkExtensionEntry {id = entry;});
      in {
        AutofillAddressEnabled = true;
        AutofillCreditCardEnabled = false;
        DisableAppUpdate = true;
        DisableFeedbackCommands = true;
        DisableFirefoxStudies = true;
        DisablePocket = true;
        DisableTelemetry = true;
        DontCheckDefaultBrowser = true;
        OfferToSaveLogins = false;
        EnableTrackingProtection = {
          Value = true;
          Locked = true;
          Cryptomining = true;
          Fingerprinting = true;
        };
        SanitizeOnShutdown = {
          FormData = true;
          Cache = true;
        };
        ExtensionSettings = mkExtensionSettings {
          "{d634138d-c276-4fc8-924b-40a0ea21d284}" = mkExtensionEntry {
            id = "1password-x-password-manager";
            pinned = true;
          };
          "wappalyzer@crunchlabz.com" = "wappalyzer";
          "uBlock0@raymondhill.net" = "ublock-origin";
          "{d7742d87-e61d-4b78-b8a1-b469842139fa}" = "vimium-ff";
          "{a4c4eda4-fb84-4a84-b4a1-f7c1cbf2a1ad}" = "refined-github-";
          "{85860b32-02a8-431a-b2b1-40fbd64c9c69}" = "github-file-icons";
          "{762f9885-5a13-4abd-9c77-433dcd38b8fd}" = "return-youtube-dislikes";
          "{74145f27-f039-47ce-a470-a662b129930a}" = "clearurls";
          "github-no-more@ihatereality.space" = "github-no-more";
          "github-repository-size@pranavmangal" = "gh-repo-size";
          "firefox-extension@steamdb.info" = "steam-database";
          "@searchengineadremover" = "searchengineadremover";
          "jid1-BoFifL9Vbdl2zQ@jetpack" = "decentraleyes";
          "trackmenot@mrl.nyu.edu" = "trackmenot";
          "{861a3982-bb3b-49c6-bc17-4f50de104da1}" = "custom-user-agent-revived";
          "{3579f63b-d8ee-424f-bbb6-6d0ce3285e6a}" = "chameleon-ext";
        };
        Preferences = mkLockedAttrs {
          "browser.aboutConfig.showWarning" = false;
          "browser.tabs.warnOnClose" = false;
          "media.videocontrols.picture-in-picture.video-toggle.enabled" = true;
          "browser.gesture.swipe.left" = "";
          "browser.gesture.swipe.right" = "";
          "browser.tabs.hoverPreview.enabled" = true;
          "browser.newtabpage.activity-stream.feeds.topsites" = false;
          "browser.topsites.contile.enabled" = false;

          "privacy.resistFingerprinting" = true;
          "privacy.resistFingerprinting.randomization.canvas.use_siphash" = true;
          "privacy.resistFingerprinting.randomization.daily_reset.enabled" = true;
          "privacy.resistFingerprinting.randomization.daily_reset.private.enabled" = true;
          "privacy.resistFingerprinting.block_mozAddonManager" = true;
          "privacy.spoof_english" = 1;

          "privacy.firstparty.isolate" = true;
          "network.cookie.cookieBehavior" = 5;
          "dom.battery.enabled" = false;

          "gfx.webrender.all" = true;
          "network.http.http3.enabled" = true;
          "network.socket.ip_addr_any.disabled" = true;
        };
      };

      profiles = {
        default = {
          id = 0; # Profile IDs must be sequential starting from 0
          isDefault = true; # Mark as default profile

          settings = {
            "zen.workspaces.continue-where-left-off" = true;
            "zen.workspaces.natural-scroll" = true;
            "zen.view.compact.hide-tabbar" = true;
            "zen.view.compact.hide-toolbar" = true;
            "zen.view.compact.animate-sidebar" = false;
            "zen.welcome-screen.seen" = true;
            "zen.urlbar.behavior" = "float";
          };

          bookmarks = {
            force = true;
            settings = [
              {
                name = "Nix sites";
                toolbar = true;
                bookmarks = [
                  {
                    name = "homepage";
                    url = "https://nixos.org/";
                  }
                  {
                    name = "wiki";
                    tags = ["wiki" "nix"];
                    url = "https://wiki.nixos.org/";
                  }
                ];
              }
            ];
          };

          spacesForce = true;
          spaces = {
            "Other" = {
              id = "c1a8f9e2-4b3d-4c8e-9f2a-1d3e5b7a9c4f";
              icon = "📌";
              position = 1000;
              theme = {
                type = "gradient";
                colors = [
                  {
                    red = 30;
                    green = 90;
                    blue = 200;
                    algorithm = "floating";
                    primary = true;
                    lightness = 50;
                    position = {
                      x = 20;
                      y = 20;
                    };
                    type = "explicit-lightness";
                  }
                  {
                    red = 100;
                    green = 160;
                    blue = 255;
                    algorithm = "floating";
                    primary = false;
                    lightness = 60;
                    position = {
                      x = 80;
                      y = 80;
                    };
                    type = "explicit-lightness";
                  }
                ];
                opacity = 0.6;
                rotation = 135;
                texture = 0.3;
              };
            };
            "Mijn KNMI" = {
              id = "d2b9e0f3-5c4e-4d9f-8e3b-2e4f6c8d0a5e";
              icon = "🌤️";
              position = 2000;
              theme = {
                type = "gradient";
                colors = [
                  {
                    red = 135;
                    green = 206;
                    blue = 235;
                    algorithm = "floating";
                    primary = true;
                    lightness = 65;
                    position = {
                      x = 50;
                      y = 10;
                    };
                    type = "explicit-lightness";
                  }
                  {
                    red = 0;
                    green = 150;
                    blue = 200;
                    algorithm = "floating";
                    primary = false;
                    lightness = 50;
                    position = {
                      x = 50;
                      y = 50;
                    };
                    type = "explicit-lightness";
                  }
                  {
                    red = 255;
                    green = 180;
                    blue = 100;
                    algorithm = "complementary";
                    primary = false;
                    lightness = 55;
                    position = {
                      x = 50;
                      y = 90;
                    };
                    type = "explicit-lightness";
                  }
                ];
                opacity = 0.55;
                rotation = 180;
                texture = 0.15;
              };
            };
            "KNMI.nl" = {
              id = "e9e22ec8-c349-494c-aa13-a0fc7703b712";
              icon = "☔";
              position = 2500;
              theme = {
                type = "gradient";
                colors = [
                  {
                    red = 0;
                    green = 100;
                    blue = 160;
                    algorithm = "floating";
                    primary = true;
                    lightness = 45;
                    position = {
                      x = 50;
                      y = 10;
                    };
                    type = "explicit-lightness";
                  }
                  {
                    red = 30;
                    green = 60;
                    blue = 120;
                    algorithm = "floating";
                    primary = false;
                    lightness = 40;
                    position = {
                      x = 50;
                      y = 50;
                    };
                    type = "explicit-lightness";
                  }
                  {
                    red = 180;
                    green = 210;
                    blue = 230;
                    algorithm = "complementary";
                    primary = false;
                    lightness = 70;
                    position = {
                      x = 50;
                      y = 90;
                    };
                    type = "explicit-lightness";
                  }
                ];
                opacity = 0.55;
                rotation = 180;
                texture = 0.15;
              };
            };
            "StayOkay" = {
              id = "e3c0f1d4-6d5f-4e0g-9f4c-3f5g7d9e1b6f";
              icon = "🏨";
              position = 3000;
              theme = {
                type = "gradient";
                colors = [
                  {
                    red = 255;
                    green = 120;
                    blue = 0;
                    algorithm = "analogous";
                    primary = true;
                    lightness = 55;
                    position = {
                      x = 50;
                      y = 50;
                    };
                    type = "explicit-lightness";
                  }
                  {
                    red = 230;
                    green = 70;
                    blue = 50;
                    algorithm = "analogous";
                    primary = false;
                    lightness = 50;
                    position = {
                      x = 10;
                      y = 50;
                    };
                    type = "explicit-lightness";
                  }
                  {
                    red = 255;
                    green = 200;
                    blue = 80;
                    algorithm = "analogous";
                    primary = false;
                    lightness = 60;
                    position = {
                      x = 90;
                      y = 50;
                    };
                    type = "explicit-lightness";
                  }
                ];
                opacity = 0.65;
                rotation = 90;
                texture = 0.5;
              };
            };
            "Zadkine" = {
              id = "f4d1e2c5-7e6g-5f1h-0g5d-4g6h8e0f2c7g";
              icon = "🎓";
              position = 4000;
              theme = {
                type = "gradient";
                colors = [
                  {
                    red = 215;
                    green = 3;
                    blue = 145;
                    algorithm = "analogous";
                    primary = true;
                    lightness = 45;
                    position = {
                      x = 20;
                      y = 80;
                    };
                    type = "explicit-lightness";
                  }
                  {
                    red = 150;
                    green = 0;
                    blue = 100;
                    algorithm = "analogous";
                    primary = false;
                    lightness = 50;
                    position = {
                      x = 50;
                      y = 50;
                    };
                    type = "explicit-lightness";
                  }
                  {
                    red = 120;
                    green = 200;
                    blue = 180;
                    algorithm = "analogous";
                    primary = false;
                    lightness = 65;
                    position = {
                      x = 80;
                      y = 20;
                    };
                    type = "explicit-lightness";
                  }
                ];
                opacity = 0.6;
                rotation = 45;
                texture = 0.35;
              };
            };
            "TCR" = {
              id = "71db8092-6cdc-4870-b9cc-e83575c14aa0";
              icon = "🏫";
              position = 5000;
              theme = {
                type = "gradient";
                colors = [
                  {
                    red = 27;
                    green = 41;
                    blue = 35;
                    algorithm = "floating";
                    primary = true;
                    lightness = 30;
                    position = {
                      x = 20;
                      y = 20;
                    };
                    type = "explicit-lightness";
                  }
                  {
                    red = 56;
                    green = 96;
                    blue = 73;
                    algorithm = "floating";
                    primary = false;
                    lightness = 50;
                    position = {
                      x = 80;
                      y = 80;
                    };
                    type = "explicit-lightness";
                  }
                ];
                opacity = 0.6;
                rotation = 0;
                texture = 0.2;
              };
            };
          };

          pinsForce = true;
          pins = {
            # Essential pins (appear in all workspaces)
            "Outlook" = {
              id = "a1b2c3d4-e5f6-47a8-b9c0-d1e2f3a4b5c6";
              url = "https://outlook.office365.com";
              isEssential = true;
              position = 100;
            };
            "iO Digital" = {
              id = "95b6b154-365f-4c5f-9e60-1c11bc922124";
              url = "https://iodigital.awsapps.com";
              isEssential = true;
              position = 101;
            };

            # Other workspace pins
            # "GitHub" = {
            #   id = "48e8a119-5a14-4826-9545-91c8e8dd3bf6";
            #   workspace = "c1a8f9e2-4b3d-4c8e-9f2a-1d3e5b7a9c4f"; # Other space
            #   url = "https://github.com";
            #   isEssential = false;
            #   position = 200;
            # };

            # Mijn KNMI workspace pins
            "Extranetten Acceptance" = {
              id = "b1c2d3e4-f5a6-47b8-c9d0-e1f2a3b4c5d6";
              workspace = "d2b9e0f3-5c4e-4d9f-8e3b-2e4f6c8d0a5e"; # Mijn KNMI space
              url = "https://mijnknmi.exons2.web.acc.knmi.cloud";
              isEssential = false;
              position = 300;
            };
            "Extranetten Production" = {
              id = "c2d3e4f5-a6b7-48c9-d0e1-f2a3b4c5d6e7";
              workspace = "d2b9e0f3-5c4e-4d9f-8e3b-2e4f6c8d0a5e"; # Mijn KNMI space
              url = "https://new.mijn.knmi.nl";
              isEssential = false;
              position = 301;
            };
            "KNMI Jobs" = {
              id = "d3e4f5a6-b7c8-49d0-e1f2-a3b4c5d6e7f9";
              workspace = "d2b9e0f3-5c4e-4d9f-8e3b-2e4f6c8d0a5e"; # Mijn KNMI space
              url = "https://api.exons2.web.acc.knmi.cloud/jobs";
              isEssential = false;
              position = 302;
            };

            # KNMI.nl workspace pins
            "KNMI.nl" = {
              id = "c049553f-c4ef-48d5-8195-3ef32872de9b";
              workspace = "e9e22ec8-c349-494c-aa13-a0fc7703b712"; # KNMI.nl space
              url = "https://www.knmi.nl/";
              isEssential = false;
              position = 310;
            };

            # StayOkay workspace pins
            "StayOkay Website" = {
              id = "d3e4f5a6-b7c8-49d0-e1f2-a3b4c5d6e7f8";
              workspace = "e3c0f1d4-6d5f-4e0g-9f4c-3f5g7d9e1b6f"; # StayOkay space
              url = "https://www.stayokay.com";
              isEssential = false;
              position = 400;
            };
            "StayOkay CMS" = {
              id = "e4f5a6b7-c8d9-40e1-f2a3-b4c5d6e7f8a9";
              workspace = "e3c0f1d4-6d5f-4e0g-9f4c-3f5g7d9e1b6f"; # StayOkay space
              url = "https://cm.stayokay.com/admin";
              isEssential = false;
              position = 401;
            };

            # TCR workspace pins
            "TCR Website" = {
              id = "c5493be7-2855-4a74-bfb8-829f7d31c666";
              workspace = "71db8092-6cdc-4870-b9cc-e83575c14aa0"; # TCR space
              url = "https://www.techniekcollegerotterdam.nl";
              isEssential = false;
              position = 600;
            };
            "TCR CMS" = {
              id = "e46de996-99c6-45f2-8909-07ba4708e2f2";
              workspace = "71db8092-6cdc-4870-b9cc-e83575c14aa0"; # TCR space
              url = "https://cms.techniekcollegerotterdam.nl/admin";
              isEssential = false;
              position = 601;
            };
            "TCR Acceptance" = {
              id = "cca6ea34-ff55-479f-a572-92964b53459c";
              workspace = "71db8092-6cdc-4870-b9cc-e83575c14aa0"; # TCR space
              url = "https://acc.techniekcollegerotterdam.nl/";
              isEssential = false;
              position = 602;
            };
            "TCR Acceptance CMS" = {
              id = "66b2c95f-666e-4b29-8b9d-012724afb87d";
              workspace = "71db8092-6cdc-4870-b9cc-e83575c14aa0"; # TCR space
              url = "https://acc-cms.techniekcollegerotterdam.nl/admin";
              isEssential = false;
              position = 603;
            };

            # StayOkay staging workspace pins
            "StayOkay Staging" = {
              id = "cbc00f4b-85be-4c65-9041-31d7d765ec81";
              workspace = "e3c0f1d4-6d5f-4e0g-9f4c-3f5g7d9e1b6f"; # StayOkay space
              url = "https://staging.stayokay.com";
              isEssential = false;
              position = 402;
            };
            "StayOkay Staging CMS" = {
              id = "ef0fadf2-fbac-43bd-8020-c7de67caa649";
              workspace = "e3c0f1d4-6d5f-4e0g-9f4c-3f5g7d9e1b6f"; # StayOkay space
              url = "https://staging.stayokay.com/admin";
              isEssential = false;
              position = 403;
            };
            "StayOkay Jobs" = {
              id = "2c41f43a-e9bb-42ee-bed3-39017c1f2827";
              workspace = "e3c0f1d4-6d5f-4e0g-9f4c-3f5g7d9e1b6f"; # StayOkay space
              url = "https://cms.stayokay.com/admin/jobs";
              isEssential = false;
              position = 404;
            };
            "StayOkay Staging Jobs" = {
              id = "5a6d58df-9705-4169-8d36-0f88205c3410";
              workspace = "e3c0f1d4-6d5f-4e0g-9f4c-3f5g7d9e1b6f"; # StayOkay space
              url = "https://staging.stayokay.com/admin/jobs";
              isEssential = false;
              position = 405;
            };

            # Zadkine workspace pins
            "Zadkine Portal" = {
              id = "f5a6b7c8-d9e0-41f2-a3b4-c5d6e7f8a9b0";
              workspace = "f4d1e2c5-7e6g-5f1h-0g5d-4g6h8e0f2c7g"; # Zadkine space
              url = "https://www.zadkine.nl";
              isEssential = false;
              position = 500;
            };
            "Zadkine Student" = {
              id = "a6b7c8d9-e0f1-42a3-b4c5-d6e7f8a9b0c1";
              workspace = "f4d1e2c5-7e6g-5f1h-0g5d-4g6h8e0f2c7g"; # Zadkine space
              url = "https://example.com/zadkine-student";
              isEssential = false;
              position = 501;
            };
          };

          containersForce = true;
          containers = {
            personal = {
              color = "purple";
              icon = "circle";
              id = 1;
              name = "Personal";
            };
          };

          search = {
            force = true;
            default = "google";
            engines = let
              nixSnowflakeIcon = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg";
            in {
              "Nix Packages" = {
                urls = [
                  {
                    template = "https://search.nixos.org/packages";
                    params = [
                      {
                        name = "type";
                        value = "packages";
                      }
                      {
                        name = "channel";
                        value = "unstable";
                      }
                      {
                        name = "query";
                        value = "{searchTerms}";
                      }
                    ];
                  }
                ];
                icon = nixSnowflakeIcon;
                definedAliases = ["np"];
              };
              "Nix Options" = {
                urls = [
                  {
                    template = "https://search.nixos.org/options";
                    params = [
                      {
                        name = "channel";
                        value = "unstable";
                      }
                      {
                        name = "query";
                        value = "{searchTerms}";
                      }
                    ];
                  }
                ];
                icon = nixSnowflakeIcon;
                definedAliases = ["nop"];
              };
              "Home Manager Options" = {
                urls = [
                  {
                    template = "https://home-manager-options.extranix.com/";
                    params = [
                      {
                        name = "query";
                        value = "{searchTerms}";
                      }
                      {
                        name = "release";
                        value = "master";
                      }
                    ];
                  }
                ];
                icon = nixSnowflakeIcon;
                definedAliases = ["hmop"];
              };
              bing.metaData.hidden = "true";
            };
          };
        };
      };
    };
  };
}
