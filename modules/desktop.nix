{
  config,
  pkgs,
  lib,
  ...
}:
let
  secretService = pkgs.writeShellScript "session-secret-service" ''
    exec /run/wrappers/bin/gnome-keyring-daemon --start --foreground --components=secrets
  '';

  waybarLaunch = pkgs.writeShellScript "waybar-launch" ''
    set -eu
    BASE="$HOME/dotfiles/.config/waybar"

    for _ in $(seq 1 50); do
      ${pkgs.awww}/bin/awww query >/dev/null 2>&1 && break
      sleep 0.1
    done

    case "''${XDG_CURRENT_DESKTOP:-}" in
      niri)
        exec ${pkgs.waybar}/bin/waybar -c "$BASE/config.jsonc" -s "$BASE/style.css"
        ;;
      sway:wlroots)
        exec ${pkgs.waybar}/bin/waybar -c "$BASE/config.sway.jsonc" -s "$BASE/style.css"
        ;;
      *)
        exec ${pkgs.waybar}/bin/waybar -c "$BASE/config.hypr.jsonc" -s "$BASE/style.css"
        ;;
    esac
  '';

  awwwRestore = pkgs.writeShellScript "awww-restore" ''
    set -eu
    for _ in $(${pkgs.coreutils}/bin/seq 1 50); do
      if ${pkgs.awww}/bin/awww query >/dev/null 2>&1; then
        ${pkgs.awww}/bin/awww restore || true
        exit 0
      fi
      ${pkgs.coreutils}/bin/sleep 0.1
    done
    echo "awww daemon did not become ready" >&2
    exit 1
  '';

  swayncLaunch = pkgs.writeShellScript "swaync-launch" ''
    set -eu
    BASE="$HOME/dotfiles/.config/swaync"
    case "''${XDG_CURRENT_DESKTOP:-}" in
      niri)
        exec ${pkgs.swaynotificationcenter}/bin/swaync -s "$BASE/style.css"
        ;;
      *)
        exec ${pkgs.swaynotificationcenter}/bin/swaync
        ;;
    esac
  '';

  cliphistStore = pkgs.writeShellScript "cliphist-store" ''
    set -eu
    ${pkgs.wl-clipboard}/bin/wl-paste --type text --watch ${pkgs.cliphist}/bin/cliphist store &
    ${pkgs.wl-clipboard}/bin/wl-paste --type image --watch ${pkgs.cliphist}/bin/cliphist store &
    wait
  '';

  swayidleBrightnessDown = pkgs.writeShellScript "swayidle-brightness-down" ''
    exec /run/current-system/sw/bin/brightnessctl -s set 10%
  '';
  swayidleBrightnessUp = pkgs.writeShellScript "swayidle-brightness-up" ''
    exec /run/current-system/sw/bin/brightnessctl -r
  '';
  swayidleLockOff = pkgs.writeShellScript "swayidle-lock-off" ''
    [ "$(cat /sys/class/power_supply/AC/online)" != 1 ] \
      && ! /run/current-system/sw/bin/pw-dump \
        | /run/current-system/sw/bin/jq -e 'any(.[]; .info.props."media.class"=="Stream/Output/Audio" and .info.state=="running")' >/dev/null \
      && loginctl lock-session
    /run/current-system/sw/bin/niri msg action power-off-monitors
  '';
  swayidleMonitorsOn = pkgs.writeShellScript "swayidle-monitors-on" ''
    /run/current-system/sw/bin/niri msg action power-on-monitors
  '';
  # swayidle -w waits for every command, so a blocking hyprlock would stall
  # its event loop and replay queued Lock/PrepareForSleep events on unlock.
  # Detach, and skip if already locked.
  swayidleLock = pkgs.writeShellScript "swayidle-lock" ''
    pidof hyprlock >/dev/null && exit 0
    (
      ${lib.getExe pkgs.hyprlock}
      loginctl unlock-session
    ) &
  '';

  swayidleLaunch = pkgs.writeShellScript "swayidle-launch" ''
    exec ${pkgs.swayidle}/bin/swayidle -w \
      timeout 480 ${swayidleBrightnessDown} resume ${swayidleBrightnessUp} \
      timeout 3600 ${swayidleLockOff} resume ${swayidleMonitorsOn} \
      lock ${swayidleLock} \
      before-sleep 'loginctl lock-session'
  '';
in
{
  # udiskie 2.7.0's keyutils tests fail on current kernels
  # (EKEYREVOKED on invalidate, invalid keyring payload in list_keys),
  # so skip the upstream test suite instead of patching each test.
  nixpkgs.overlays = [
    (final: prev: {
      udiskie = prev.udiskie.overridePythonAttrs { doCheck = false; };
    })
  ];

  # ===== desktop base (entire system) =====
  services.desktopManager.gnome.enable = true;
  services.desktopManager.plasma6.enable = true;
  services.displayManager.defaultSession = "niri";
  programs.ssh.askPassword = "${pkgs.seahorse}/libexec/seahorse/ssh-askpass";
  programs.niri.enable = true;

  # Use GNOME Keyring as Secret Service in GNOME, niri and Plasma sessions.
  home-manager.sharedModules = [
    {
      xdg.dataFile."dbus-1/services/org.freedesktop.secrets.service".text = ''
        [D-BUS Service]
        Name=org.freedesktop.secrets
        Exec=${secretService}
      '';
      xdg.configFile = lib.genAttrs
        [ "autostart/gnome-keyring-secrets.desktop" "autostart/gnome-keyring-pkcs11.desktop" ]
        (name: {
          text = ''
            [Desktop Entry]
            Type=Application
            Name=GNOME Keyring
            Exec=/run/wrappers/bin/gnome-keyring-daemon --start --components=${
              if lib.hasInfix "pkcs11" name then "pkcs11" else "secrets"
            }
            NoDisplay=true
            X-GNOME-Autostart-Phase=PreDisplayServer
            X-GNOME-AutoRestart=false
            X-GNOME-Autostart-Notify=true
          '';
        }) // {
        # KDE apps must use GNOME Keyring. kwalletd6 proxies the KWallet D-Bus
        # API to the Secret Service, ksecretd (KDE's own store) must not claim
        # org.freedesktop.secrets, otherwise the winner depends on login order.
        "kwalletrc".text = ''
          [Wallet]
          Enabled=true
          First Use=false

          [KSecretD]
          Enabled=false

          [org.freedesktop.secrets]
          apiEnabled=false
        '';
        # Sandboxed apps in a Plasma session would otherwise get KDE's Secret
        # portal backend, which is backed by ksecretd.
        "xdg-desktop-portal/kde-portals.conf".text = ''
          [preferred]
          default=kde
          org.freedesktop.impl.portal.Secret=gnome-keyring;
        '';
      };
    }
  ];
  xdg.portal.config.niri."org.freedesktop.impl.portal.Secret" = lib.mkForce "gnome-keyring";
  programs.hyprlock.enable = true;
  # hyprlock force-enables hypridle; idle is handled by swayidle below.
  services.hypridle.enable = lib.mkForce false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    jack.enable = true;
  };

  xdg.portal = {
    enable = true;
    extraPortals = with pkgs; [
      xdg-desktop-portal-gtk
    ];
  };

  security.polkit.enable = true;
  systemd.user.services.polkit-gnome-authentication-agent-1 = {
    description = "polkit-gnome authentication agent";
    unitConfig = {
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
    };
    serviceConfig = {
      ExecStart = "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1";
      Restart = "on-failure";
    };
    wantedBy = [ "graphical-session.target" ];
  };
  systemd.user.services = {
    udiskie = {
      description = "udiskie automount daemon";
      unitConfig = {
        PartOf = [ "graphical-session.target" ];
        After = [ "graphical-session.target" ];
      };
      serviceConfig = {
        ExecStart = "${lib.getExe pkgs.udiskie} -a -t --notify";
        Restart = "on-failure";
      };
      wantedBy = [ "graphical-session.target" ];
    };

    cliphist-store = {
      description = "cliphist clipboard store";
      unitConfig = {
        PartOf = [ "graphical-session.target" ];
        After = [ "graphical-session.target" ];
      };
      serviceConfig = {
        ExecStart = "${cliphistStore}";
        Restart = "on-failure";
      };
      wantedBy = [ "graphical-session.target" ];
    };

    awww = {
      description = "Wallpaper daemon";
      unitConfig = {
        PartOf = [ "graphical-session.target" ];
        After = [ "graphical-session.target" ];
      };
      serviceConfig = {
        ExecStart = "${pkgs.awww}/bin/awww-daemon";
        ExecStartPost = awwwRestore;
        Restart = "on-failure";
      };
      wantedBy = [ "graphical-session.target" ];
    };

    waybar = {
      description = "Waybar status bar";
      unitConfig = {
        PartOf = [ "graphical-session.target" ];
        After = [
          "graphical-session.target"
          "awww.service"
          "swaync.service"
        ];
        Wants = [
          "awww.service"
          "swaync.service"
        ];
      };
      serviceConfig = {
        ExecStart = waybarLaunch;
        Restart = "on-failure";
        Environment = [ "PATH=/etc/profiles/per-user/%u/bin:/run/current-system/sw/bin" ];
      };
      wantedBy = [ "graphical-session.target" ];
    };

    swaync = {
      description = "SwayNC notification daemon for Waybar";
      unitConfig = {
        PartOf = [ "waybar.service" ];
        After = [ "graphical-session.target" ];
      };
      serviceConfig = {
        Type = "dbus";
        BusName = "org.freedesktop.Notifications";
        ExecStart = swayncLaunch;
        Restart = "on-failure";
      };
    };

    swayidle = {
      description = "Idle manager for Wayland";
      unitConfig = {
        PartOf = [ "graphical-session.target" ];
        After = [ "graphical-session.target" ];
      };
      serviceConfig = {
        ExecStart = swayidleLaunch;
        Restart = "on-failure";
        Environment = [ "PATH=/run/current-system/sw/bin" ];
      };
      wantedBy = [ "graphical-session.target" ];
    };
  };
  services.gnome.gnome-keyring.enable = true;
  security.pam.services.login.enableGnomeKeyring = true;
  security.pam.services.greetd.enableGnomeKeyring = true;

  services.upower.enable = true;

  services.xserver.enable = true;
  # TUI greeter on tty1 instead of GDM; sessions come from the same
  # wayland-sessions/xsessions entries GDM would list (niri, GNOME).
  services.greetd = {
    enable = true;
    settings.default_session.command = lib.concatStringsSep " " [
      "${pkgs.tuigreet}/bin/tuigreet"
      "--time"
      "--remember"
      "--remember-session"
      "--asterisks"
      "--sessions ${config.services.displayManager.sessionData.desktops}/share/wayland-sessions"
      "--xsessions ${config.services.displayManager.sessionData.desktops}/share/xsessions"
    ];
  };

  services.keyd = {
    enable = true;

    keyboards.default.settings.main = {
      pageup = "noop";
      pagedown = "noop";

      rightcontrol = "rightcontrol";

      assistant = "rightmeta";

      delete = "timeout(noop, 300, coffee)";
    };
  };

  virtualisation.libvirtd = {
    enable = true;
    qemu = {
      package = pkgs.qemu_kvm;
      swtpm.enable = true;
    };
  };
  programs.virt-manager.enable = true;

  services.power-profiles-daemon.enable = true;

  # Bluetooth
  hardware.bluetooth.enable = true;
  hardware.bluetooth.powerOnBoot = true;
  services.blueman.enable = true;

  services.udev.extraRules = ''
    ACTION=="add", SUBSYSTEM=="usb", KERNEL=="1-14", ATTR{idVendor}=="8087", ATTR{idProduct}=="0a2b", ATTR{authorized}="0"
  '';

  fonts = {
    packages = with pkgs; [
      crimson-pro
      ibm-plex
      monaspace
      plemoljp
      victor-mono
      zilla-slab
      (callPackage ../pkgs/yuki-code.nix { })
      (callPackage ../pkgs/yusei-magic.nix { })
      (callPackage ../pkgs/zen-maru-gothic.nix { })
      noto-fonts
      noto-fonts-cjk-sans
      noto-fonts-cjk-serif
      noto-fonts-color-emoji
      biz-ud-gothic
      iosevka-bin
      nerd-fonts.symbols-only
      (runCommand "harano-aji-fonts" { } ''
        mkdir -p "$out/share/fonts/opentype"
        ln -s ${texlivePackages.haranoaji.tex}/fonts/opentype/public/haranoaji/*.otf "$out/share/fonts/opentype/"
        ln -s ${texlivePackages.haranoaji-extra.tex}/fonts/opentype/public/haranoaji-extra/*.otf "$out/share/fonts/opentype/"
      '')
    ];
    fontconfig.defaultFonts = {
      sansSerif = [
        "Victor Mono"
        "Noto Sans CJK JP"
      ];
      serif = [
        "Victor Mono"
        "Noto Serif CJK JP"
      ];
      monospace = [
        "Victor Mono"
        "Noto Sans CJK JP"
        "Symbols Nerd Font Mono"
      ];
      emoji = [ "Noto Color Emoji" ];
    };
  };

  environment.systemPackages = with pkgs; [
    awww
    brightnessctl
    jq
    waybar
    swaynotificationcenter
    rofi
    swayidle
    wl-clipboard
    kitty
    cliphist
    swtpm
    udiskie
    usbutils
    wtype
    # niri 26.04+ provides X11 exclusively through xwayland-satellite
    # (on-demand). Without it there is no X server at all: DISPLAY stays empty
    # and X clients (Steam, etc.) fail with "Unable to open a connection to X".
    xwayland-satellite
  ];
}
