{ ... }: {
  flake.nixosModules.system = { config, lib, ... }: {
    options.hardware.laptop.enable = lib.mkEnableOption "laptop power management, lid-switch handling, and fingerprint reader";

    config = lib.mkMerge [
      {
        nixpkgs.config.allowUnfree = true;
        nix.settings.experimental-features = [
          "nix-command"
          "flakes"
        ];

        nix.gc = {
          automatic = true;
          dates = "weekly";
          options = "--delete-older-than 1d";
        };

        programs.nix-ld.enable = true;

        networking.networkmanager.enable = true;
        services.openssh.enable = true;

        # Set your time zone.
        time.timeZone = "Europe/Stockholm";

        # Select internationalisation properties.
        i18n.defaultLocale = "en_US.UTF-8";

        i18n.extraLocaleSettings = {
          LC_ADDRESS = "sv_SE.UTF-8";
          LC_IDENTIFICATION = "sv_SE.UTF-8";
          LC_MEASUREMENT = "sv_SE.UTF-8";
          LC_MONETARY = "sv_SE.UTF-8";
          LC_NAME = "sv_SE.UTF-8";
          LC_NUMERIC = "sv_SE.UTF-8";
          LC_PAPER = "sv_SE.UTF-8";
          LC_TELEPHONE = "sv_SE.UTF-8";
          LC_TIME = "sv_SE.UTF-8";
        };

        # Configure keymap in X11
        services.xserver.xkb = {
          layout = "se";
          variant = "nodeadkeys";
        };

        # Configure console keymap
        console.keyMap = "sv-latin1";
      }

      (lib.mkIf config.hardware.laptop.enable {
        services.power-profiles-daemon.enable = true;
        services.thermald.enable = config.hardware.cpu.intel.updateMicrocode;
        powerManagement.powertop.enable = false;

        services.logind.settings.Login = {
          HandleLidSwitchDocked = "ignore";
          HandleLidSwitch = "suspend";
          HandleLidSwitchExternalPower = "lock";
        };

        services.fprintd.enable = true;

        # The Goodix MOC sensor (27c6:609c) is runtime-autosuspended after 2s by
        # libfprint's hwdb entry. After s2idle resume the first verify then hits a
        # sleeping sensor and fails with "transfer timed out", which makes
        # hyprlock print "Fingerprint auth disabled (unknown error)" for that lock.
        # Keep the sensor powered. Runs after 60-autosuspend.rules, so it wins.
        services.udev.extraRules = ''
          ACTION=="add|change", SUBSYSTEM=="usb", ATTR{idVendor}=="27c6", ATTR{idProduct}=="609c", ATTR{power/control}="on"

          # With the lid closed (in a bag) the touchpad (PIXA3854, GPIO 8) and
          # touchscreen (CSW1322, GPIO 12) report constant contact and wake s2idle
          # via IRQ 7 (pinctrl_amd) every ~30s (seen 2026-12-04: 39 wakes). Each
          # wake starts a hyprlock fingerprint verify that logind then interrupts by
          # re-suspending, after which the next verify fails with "transfer timed
          # out". Lid-open (ACPI, IRQ 9) and keyboard wakes are unaffected.
          # Tested live 2026-12-04: wakeup=disabled gave one clean 25 min suspend.
          # "bind" is included because power/wakeup only exists once i2c_hid_acpi probes.
          ACTION=="add|bind", SUBSYSTEM=="i2c", KERNEL=="i2c-PIXA3854:00", ATTR{power/wakeup}="disabled"
          ACTION=="add|bind", SUBSYSTEM=="i2c", KERNEL=="i2c-CSW1322:00", ATTR{power/wakeup}="disabled"
        '';

        # fprintd is normally D-Bus activated by hyprlock, which hypridle starts
        # from before_sleep_cmd *after* logind has begun suspending. fprintd then
        # cannot take its sleep delay inhibitor ("OperationInProgress"), never
        # suspends/resumes the Goodix sensor cleanly, and leaves a stale claim.
        # Keeping it running from boot makes it hold the inhibitor before sleep.
        systemd.services.fprintd = {
          wantedBy = [ "multi-user.target" ];
          serviceConfig.ExecStart = [
            ""
            "${config.services.fprintd.package}/libexec/fprintd --no-timeout"
          ];
        };

        # After long (overnight) s2idle suspends, systemd's 3-minute watchdog has
        # killed logind/journald at the instant of resume (seen 2026-11-08, 11-27,
        # 12-01, 12-02). logind then never sends PrepareForSleep(false), so
        # hyprlock does not start fingerprint verification, and niri/NetworkManager
        # lose track of the session. Experiment: disable the watchdog on both and
        # see whether the post-resume failures go away.
        systemd.services.systemd-logind.serviceConfig.WatchdogSec = lib.mkForce "0";
        systemd.services.systemd-journald.serviceConfig.WatchdogSec = lib.mkForce "0";
      })
    ];
  };
}
