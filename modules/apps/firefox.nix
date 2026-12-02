{ ... }:
let
  basePreferences = {
    "browser.translations.neverTranslateLanguages" = "sv";
    "browser.startup.homepage" = "http://home-pve-1.rapp.rocks:3000";
    "browser.newtabpage.enabled" = false;
    "browser.tabs.inTitlebar" = 0;
    "browser.download.autohideButton" = true;
    "browser.theme.content-theme" = 2;
    "browser.theme.native-theme" = false;
    "extensions.activeThemeID" = "{f2b832a9-f0f5-4532-934c-74b25eb23fb9}";
    "sidebar.verticalTabs" = true;
    "sidebar.position_start" = false;
    "sidebar.visibility" = "always-show";
    "sidebar.main.tools" = "{446900e4-71c2-419f-a6a7-df9c091e268b}";
    "privacy.trackingprotection.enabled" = true;
    "media.eme.enabled" = true;
  };

  policies = {
    DisableTelemetry = true;
    DisableFirefoxStudies = true;
    DisplayBookmarksToolbar = "never"; # alternatives: "always" or "newtab"
    DisplayMenuBar = "default-off"; # alternatives: "always", "never" or "default-on"
    SearchBar = "unified"; # alternative: "separate"
  };

  baseExtensions = {
    # Privacy Badger
    "jid1-MnnxcxisBPnSXQ@jetpack" = {
      install_url = "https://addons.mozilla.org/firefox/downloads/latest/privacy-badger17/latest.xpi";
      installation_mode = "force_installed";
      private_browsing = true;
    };
    # Dark reader
    "addon@darkreader.org" = {
      install_url = "https://addons.mozilla.org/firefox/downloads/latest/addon@darkreader.org/latest.xpi";
      installation_mode = "force_installed";
      private_browsing = true;
    };
  };

  bitwardenExtension = {
    "{446900e4-71c2-419f-a6a7-df9c091e268b}" = {
      install_url = "https://addons.mozilla.org/firefox/downloads/latest/{446900e4-71c2-419f-a6a7-df9c091e268b}/latest.xpi";
      installation_mode = "force_installed";
      private_browsing = true;
    };
  };

  keeperExtension = {
    "KeeperFFStoreExtension@KeeperSecurityInc" = {
      install_url = "https://addons.mozilla.org/firefox/downloads/file/4969396/keeper_password_manager-18.1.1.xpi";
      installation_mode = "force_installed";
      private_browsing = true;
    };
  };

  personalExtensions = {
    # Obsidian Web Clipper
    "clipper@obsidian.md" = {
      install_url = "https://addons.mozilla.org/firefox/downloads/latest/clipper@obsidian.md/latest.xpi";
      installation_mode = "force_installed";
      private_browsing = true;
    };
  };

  searchEngines = {
    Add = [
      {
        "Name" = "NixOS Options";
        "URLTemplate" =
          "https://search.nixos.org/options?channel=unstable&include_modular_service_options=1&include_nixos_options=1&query={searchTerms}";
        "Alias" = "nixo";
      }
      {
        "Name" = "NixOS Packages";
        "URLTemplate" = "https://search.nixos.org/packages?channel=unstable&query={searchTerms}";
        "Alias" = "nixp";
      }
      {
        "Name" = "Akind Building Floorplan";
        "URLTemplate" = "https://floor-plan.akind.tech/index.html?room={searchTerms}";
        "Alias" = "fp";
      }
      {
        "Name" = "Akind Github repos search";
        "URLTemplate" = "https://github.com/orgs/akindgroup/repositories?q={searchTerms}";
        "Alias" = "gita";
      }
    ];
  };
in
{
  flake.nixosModules.firefox =
    { config, lib, ... }:
    let
      isWork = config.preferences.host.isWork;

      # Select Keeper for work host, Bitwarden for personal/all others
      passwordManagerExtension = if isWork then keeperExtension else bitwardenExtension;

      # Only add Bitwarden sidebar preference if not on work host
      sidebarPreferences =
        if isWork then
          { "sidebar.main.tools" = "KeeperFFStoreExtension@KeeperSecurityInc"; }
        else
          {
            "sidebar.main.tools" = "{446900e4-71c2-419f-a6a7-df9c091e268b}";
          };
    in
    {
      programs.firefox = {
        enable = true;
        preferences =
          basePreferences
          // sidebarPreferences
          // {
            "widget.wayland.fractional-scale.enabled" = true;
            "browser.urlbar.showSearchSuggestionsFirst" = false;
            "widget.use-xdg-desktop-portal.file-picker" = 1;
          };

        policies = policies // {
          EnableTrackingProtection = {
            Value = true;
            Locked = true;
            Cryptomining = true;
            Fingerprinting = true;
          };
          DisablePocket = true;
          DisableFirefoxAccounts = true;
          DisableAccounts = true;
          DisableFirefoxScreenshots = true;
          OverrideFirstRunPage = "";
          OverridePostUpdatePage = "";
          OfferToSaveLogins = false;
          DontCheckDefaultBrowser = true;

          SearchEngines = searchEngines // {
            Remove = [
              "eBay"
              "Bing"
              "Ecosia"
              "Wikipedia"
              "Perplexity"
            ];
            Default = "Google";
          };

          ExtensionSettings =
            baseExtensions
            // passwordManagerExtension
            // lib.optionalAttrs (!isWork) personalExtensions
            // {
              "*".installation_mode = "blocked"; # blocks all addons except the ones specified here

              # Dark theme
              "{f2b832a9-f0f5-4532-934c-74b25eb23fb9}" = {
                install_url = "https://addons.mozilla.org/firefox/downloads/latest/{f2b832a9-f0f5-4532-934c-74b25eb23fb9}/latest.xpi";
                installation_mode = "force_installed";
              };
              # Adguard adblocker
              "adguardadblocker@adguard.com" = {
                install_url = "https://addons.mozilla.org/firefox/downloads/latest/adguardadblocker@adguard.com/latest.xpi";
                installation_mode = "force_installed";
                private_browsing = true;
              };
            };
        };
      };

      environment.variables.BROWSER = "firefox";
      xdg.mime.enable = true;
      xdg.mime.defaultApplications = {
        "application/pdf" = "firefox.desktop";
        "default-web-browser" = [ "firefox.desktop" ];
        "text/html" = [ "firefox.desktop" ];
        "text/xml" = [ "firefox.desktop" ];
        "x-scheme-handler/http" = [ "firefox.desktop" ];
        "x-scheme-handler/https" = [ "firefox.desktop" ];
      };
    };
}
