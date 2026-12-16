{ ... }: {
  flake.nixosModules.niri = { pkgs, ... }: {

    programs.niri.enable = true;

    xdg.portal.enable = true;
    xdg.portal.extraPortals = [ pkgs.kdePackages.xdg-desktop-portal-kde ];
    xdg.portal.config.niri = {
      "org.freedesktop.impl.portal.FileChooser" = [ "kde" ];
    };

    environment.sessionVariables = {
      NIXOS_OZONE_WL = "1";
      ## Needed for theme-switcher.sh
      XDG_DATA_DIRS = [
        "${pkgs.gsettings-desktop-schemas}/share/gsettings-schemas/${pkgs.gsettings-desktop-schemas.name}"
      ];
    };

    qt = {
      enable = true;
      platformTheme = "kde";
      style = "breeze";
    };

    programs.dconf.enable = true;

    programs.gdk-pixbuf.modulePackages = [ pkgs.librsvg ]; # Fix for svg icons in Rofi

    environment.systemPackages = with pkgs; [
      xwayland-satellite
      alacritty
      ghostty
      fuzzel
      rofi-unwrapped
      nwg-look
      adwaita-icon-theme
      ffmpegthumbnailer
      swaybg

      unzip

      xdg-utils

      signal-desktop

      wireguard-tools

      satty
      slurp
      wf-recorder
      ueberzugpp
      nirius

      wl-clipboard
      brightnessctl
      cliphist
      kanshi
      swayosd
      swaylock-effects
      libnotify

      ## THEMING

      gsettings-desktop-schemas
      glib

      qt6.qtimageformats

      kdePackages.plasma-workspace
      kdePackages.dolphin
      kdePackages.systemsettings
      kdePackages.knewstuff
      kdePackages.kamoso

      kdePackages.breeze
      kdePackages.breeze-icons
      kdePackages.kio
      kdePackages.kio-extras
      kdePackages.plasma-integration

      #kdePackages.kde-gtk-config
      #kdePackages.qtstyleplugin-kvantum
    ];

    systemd.user.services.kanshi = {
      enable = true;
      description = "Kanshi monitor service";
      bindsTo = [ "graphical-session.target" ];
      wantedBy = [ "graphical-session.target" ]; # Adds it to the target's startup list
      after = [ "graphical-session.target" ];
      serviceConfig = {
        Type = "simple";
        ExecStart = "${pkgs.kanshi}/bin/kanshi";
      };
    };
  };
}
