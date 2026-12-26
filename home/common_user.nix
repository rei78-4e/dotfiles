{
  config,
  pkgs,
  inputs,
  lib,
  userName,
  standalone ? false,
  ...
}:
let
  dotfilesDir = "${config.home.homeDirectory}/dotfiles";
  npmGlobalDir = "${config.home.homeDirectory}/.npm-global";
  bunInstallDir = "${config.home.homeDirectory}/.cache/.bun";
  bunBinDir = "${bunInstallDir}/bin";

  system = pkgs.stdenv.hostPlatform.system;

  wlmstr = inputs.wlmstr.packages.${system}.default;
  zathura-gui = inputs.zathura-gui.packages.${system}.default;
  niri-float-sticky = inputs.niri-float-sticky.packages.${system}.default;
  niri-scratchpad = inputs.niri-scratchpad.packages.${system}.default;
  niri-window-hooks = inputs.niri-window-hooks.packages.${system}.default;
  denki-yoho = inputs.denki-yoho.packages.${system}.default;
  # evil-helix exposed as `ehx` so it doesn't collide with helix-git's `hx`
  evil-helix-ehx = pkgs.runCommand "evil-helix-ehx" { } ''
    mkdir -p $out/bin
    ln -s ${inputs.evil-helix.packages.${system}.default}/bin/hx $out/bin/ehx
  '';

  agy = inputs.antigravity.packages.${system}.default;

  helix-git = inputs.helix-git.packages.${system}.helix.override {
    grammarOverlays = [
      (_final: prev: {
        perl = prev.perl.overrideAttrs (old: {
          env = old.env // {
            CFLAGS = "${old.env.CFLAGS} -std=c11";
          };
        });
      })
    ];
  };

  # Pin Chromium/Electron to GNOME Keyring; on niri they can't detect it and
  # fall back to the unencrypted "basic" store.
  passwordStoreFlag = "--password-store=gnome-libsecret";
  google-chrome = pkgs.google-chrome.override { commandLineArgs = passwordStoreFlag; };
  chromium = pkgs.chromium.override { commandLineArgs = passwordStoreFlag; };
  # Discord 1.0.171 resolves core modules only through build_info.json's
  # localModulesRoot (see NixOS/nixpkgs#596428). The pinned nixpkgs predates
  # that fix, so patch it in here until nixos-unstable includes it.
  discord =
    let
      base = pkgs.discord.override { commandLineArgs = passwordStoreFlag; };
      patchedUnwrapped = base.passthru.unwrappedDiscord.overrideAttrs (old: {
        nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ pkgs.jq ];
        postInstall = (old.postInstall or "") + ''
          for app in $out/opt/*/; do
            jq --arg root "''${app}modules" \
              '. + { disableUpdater: true, localModulesRoot: $root }' \
              "$app/resources/build_info.json" > build_info.json
            install -m444 build_info.json "$app/resources/build_info.json"
          done
        '';
      });
    in
    base.override { unwrappedDiscord = patchedUnwrapped; };
  slack = pkgs.slack.overrideAttrs (old: {
    postFixup = (old.postFixup or "") + ''
      wrapProgram $out/bin/slack --add-flags ${passwordStoreFlag}
    '';
  });

  emacsClient = pkgs.writeShellScriptBin "emacs" ''
    exec ${lib.getExe' pkgs.emacs-pgtk "emacsclient"} --create-frame "$@"
  '';
  emacsScratch = pkgs.writeShellScriptBin "emacs-scratch" ''
    # A second PGTK instance crashes while the daemon is running.  Make the
    # scratchpad a titled, floating frame in the existing daemon instead.
    exec ${lib.getExe' pkgs.emacs-pgtk "emacsclient"} \
      --create-frame \
      --frame-parameters='((title . "Scratchpad Emacs"))' \
      "$@"
  '';
  orgGitSync = pkgs.writeShellApplication {
    name = "org-git-sync";
    runtimeInputs = with pkgs; [
      coreutils
      git
    ];
    text = ''
      org_dir="${config.home.homeDirectory}/org"

      if [[ ! -e "$org_dir/.git" ]]; then
        echo "org-git-sync: $org_dir is not a Git repository" >&2
        exit 1
      fi

      cd "$org_dir"
      git add .

      if ! git diff --cached --quiet; then
        changed_files_list="$(git diff --cached --name-only | paste -sd, -)"
        git commit -m "org mode changes: $changed_files_list"
      fi

      git pull --rebase
      git push
    '';
  };

  # `nix.gc` is a system service and does not manage profiles in this user's
  # XDG state directory.  Expire their generations before the nightly system
  # GC so their auto roots can become collectable.
  nixProfilePrune = pkgs.writeShellApplication {
    name = "nix-profile-prune";
    runtimeInputs = [ pkgs.nix ];
    text = ''
      for profile in \
        "${config.home.homeDirectory}/.local/state/nix/profiles/profile" \
        "${config.home.homeDirectory}/.local/state/nix/profiles/home-manager"; do
        if [[ -L "$profile" ]]; then
          nix-env --profile "$profile" --delete-generations 7d
        fi
      done
    '';
  };
  packages = with pkgs; [
    # ===== git =====
    git
    gh
    ghq
    difftastic

    cowsay
    fortune

    mosh

    # ===== Editor =====
    vim-full
    # neovim
    # helix-git
    evil-helix-ehx
    tree-sitter
    zed-editor

    # ===== TUI =====
    yazi
    fzf
    fastfetch
    lazygit
    btop
    # htop
    wiremix

    # ===== Shell =====
    fish
    nushell

    # ===== cli =====
    fd
    ripgrep
    eza
    bat
    dust
    zip
    unzip
    tokei
    wget
    jq
    tmux-mem-cpu-load

    nil
    mediainfo

    # ===== nix =====
    statix
    deadnix

    # ===== Media =====
    ffmpeg
    imagemagick

    # ===== PL =====
    cargo
    go
    gopls
    zig
    zls
    bun
    nodejs
    typescript
    clang
    clang-tools
    llvm
    lld
    basedpyright
    ruff

    # ===== Clojure =====
    babashka # bb

    tailscale

    # ===== Typst =====
    typst
    typstyle
    tinymist

    chafa

    # ===== AI =====
    # codex
    claude-code
    opencode
    agy

    # ===== auth =====
    gnupg
    pinentry-qt

    # ===== Applications that do not require the host graphical stack =====
    restic
    nerd-fonts.symbols-only
    nerd-fonts.jetbrains-mono
    libnotify
    wl-clipboard
    wlrctl
    bluetui
    pulsemixer
    brightnessctl
    playerctl
    ffmpegthumbnailer
  ];

  # NixOS owns its graphical stack, so keeping these in its closure is useful.
  # On a generic Linux host, use the distro packages (or Flatpak) instead: they
  # use the host's GL, portal, input-method, and desktop integration directly.
  graphicalPackages = with pkgs; [
    # The user service uses an absolute store path, but interactive commands
    # still need the package in the user profile.
    kitty
    cool-retro-term
    spotify
    # google-chrome
    zathura
    sioyek
    pinta
    inkscape
    gimp
    nautilus
    loupe
    clapper # video viewer
    showtime
    libreoffice
    firefox
    discord
    fractal
    slack
    gnome-text-editor
    gnome-tweaks
    bibata-cursors # selected as the Plasma cursor theme
    kdePackages.kdenlive
    # shotcut
    mpv
    ghostty
    vlc
    mpvpaper
    wlmstr
    zathura-gui
    chromium
    geeqie
    # digikam
    prismlauncher
    niri-float-sticky
    niri-scratchpad
    niri-window-hooks
    denki-yoho
    gnome-calendar
    cmark-gfm
    eww
    pulseaudio
  ];

  # Keep small daily tools that Fedora's enabled repositories do not provide.
  standaloneNixPackages = with pkgs; [
    lazygit
    yazi
    victor-mono
  ];

  mkConfigLink = name: config.lib.file.mkOutOfStoreSymlink "${dotfilesDir}/.config/${name}";
in
{
  config = {
    home.username = lib.mkDefault userName;
    home.homeDirectory = lib.mkDefault "/home/${config.home.username}";
    home.stateVersion = "24.11";

    programs.home-manager.enable = true;

    programs.gpg.enable = true;
    services.gpg-agent = {
      enable = true;
      enableZshIntegration = true;
      pinentry.package = pkgs.pinentry-qt;
      defaultCacheTtl = 43200;
      maxCacheTtl = 43200;
    };

    programs.zsh = {
      enable = true;
      dotDir = "${config.home.homeDirectory}/.config/zsh";
      enableCompletion = false;
      initContent = ''
        if [ -f "${dotfilesDir}/.zshrc" ]; then
          source "${dotfilesDir}/.zshrc"
        fi
      '';
    };

    programs.obs-studio = lib.mkIf (!standalone) {
      enable = true;

      plugins = with pkgs.obs-studio-plugins; [
        obs-pipewire-audio-capture
      ];
    };
    programs.direnv = {
      enable = true;
      nix-direnv.enable = true;

      config.global.hide_env_diff = true;
    };

    # GTK settings are owned by Plasma's GTK Config (kded gtkconfig), which
    # rewrites ~/.gtkrc-2.0 and ~/.config/gtk-{3,4}.0/settings.ini with
    # QSaveFile. That replaces Home Manager's symlinks with real files, so
    # managing them here only causes backup collisions at activation.
    # Cursor theme: set it in System Settings -> Appearance -> Cursors;
    # Plasma propagates it to GTK applications.

    programs.tmux = {
      enable = true;
      package = pkgs.tmux;
      plugins = with pkgs.tmuxPlugins; [
        sensible
        yank
        battery
        cpu
        resurrect
        continuum
        {
          plugin = rose-pine;
          extraConfig = "set -g @rose_pine_variant 'dawn'";
        }
      ];
      extraConfig = "source-file ${dotfilesDir}/.config/tmux/tmux.conf";
    };

    programs.emacs = lib.mkIf (!standalone) {
      enable = true;
      package = pkgs.emacs-pgtk;
      extraPackages = epkgs: [
        epkgs.jinx
        (epkgs.treesit-grammars.with-grammars (grammars: [
          grammars.tree-sitter-typst
        ]))
      ];
    };
    services.emacs = lib.mkIf (!standalone) {
      enable = true;
      startWithUserSession = "graphical";
      defaultEditor = true;
      client.enable = false;
      extraOptions = [
        "--no-init-file"
        "--load"
        "${dotfilesDir}/.config/emacs/early-init.el"
        "--load"
        "${dotfilesDir}/.config/emacs/init.el"
      ];
    };

    targets.genericLinux.enable = true;

    # ===== packages =====
    # A standalone Fedora host owns day-to-day packages through DNF.  Keep this
    # list for NixOS, where it is part of the declarative system closure.
    home.packages =
      lib.optionals standalone standaloneNixPackages
      ++ lib.optionals (!standalone) (
        packages
        ++ graphicalPackages
        ++ [
          (lib.hiPrio emacsClient)
          emacsScratch
        ]
      );

    home.sessionVariables = {
      NPM_CONFIG_PREFIX = npmGlobalDir;
      BUN_INSTALL = bunInstallDir;
      CC = "clang";
      CXX = "clang++";
      LD = "lld";
    };
    home.sessionPath = [
      "${npmGlobalDir}/bin"
      bunBinDir
    ];

    xdg.enable = true;
    xdg.configFile = {
      # programs.tmux generates tmux/tmux.conf, so the repo config may not take
      # that name in $HOME. It is sourced by absolute path from extraConfig
      # instead of being linked.
      "tmux/clipboard.sh" = {
        source = config.lib.file.mkOutOfStoreSymlink "${dotfilesDir}/.config/tmux/clipboard.sh";
      };
      "nvim" = {
        source = mkConfigLink "nvim";
        recursive = false;
      };
      "emacs" = {
        source = mkConfigLink "emacs";
        recursive = false;
      };
      # Enchant (used by Emacs's jinx) looks here for user dictionaries; the
      # Emacs daemon's systemd environment may not carry XDG_DATA_DIRS.
      "enchant/hunspell" = lib.mkIf (!standalone) {
        source = "${pkgs.hunspellDicts.en_US}/share/hunspell";
      };
      "fastfetch" = {
        source = mkConfigLink "fastfetch";
        recursive = false;
      };
      "helix" = {
        source = mkConfigLink "helix";
        recursive = false;
      };
      "kitty" = {
        source = mkConfigLink "kitty";
        recursive = false;
      };
      "git" = {
        source = mkConfigLink "git";
        recursive = false;
      };
      "yazi" = {
        source = mkConfigLink "yazi";
        recursive = false;
      };
      "vim" = {
        source = mkConfigLink "vim";
        recursive = false;
      };
      "rofi" = {
        source = mkConfigLink "rofi";
        recursive = false;
      };
      "spot" = {
        source = mkConfigLink "spot";
        recursive = false;
      };
      "fish" = {
        source = mkConfigLink "fish";
        recursive = false;
      };
      "ziggity" = {
        source = mkConfigLink "ziggity";
        recursive = false;
      };
      "opencode" = {
        source = mkConfigLink "opencode";
        recursive = false;
      };
      "hypr" = {
        source = mkConfigLink "hypr";
        recursive = false;
      };
      "niri" = {
        source = mkConfigLink "niri";
        recursive = false;
      };
      "ghostty" = {
        source = mkConfigLink "ghostty";
        recursive = false;
      };
      "waybar" = {
        source = mkConfigLink "waybar";
        recursive = false;
      };
      "noctalia" = {
        source = mkConfigLink "noctalia";
        recursive = false;
      };
      "wlmstr" = {
        source = mkConfigLink "wlmstr";
        recursive = false;
      };
      "eww" = {
        source = mkConfigLink "eww";
        recursive = false;
      };
      "obs-studio" = {
        source = mkConfigLink "obs-studio";
        recursive = false;
      };
      "zed" = {
        source = mkConfigLink "zed";
        recursive = false;
      };
      # Minimal user fontconfig rules: CJK fallback for the UI font and
      # upright Nerd Font icons under italic text.
      "fontconfig/conf.d/60-victor-mono-japanese.conf" = {
        source = config.lib.file.mkOutOfStoreSymlink "${dotfilesDir}/.config/fontconfig/conf.d/60-victor-mono-japanese.conf";
      };
      "fontconfig/conf.d/61-icons-upright.conf" = {
        source = config.lib.file.mkOutOfStoreSymlink "${dotfilesDir}/.config/fontconfig/conf.d/61-icons-upright.conf";
      };
    };

    xdg.desktopEntries.emacs = lib.mkIf (!standalone) {
      name = "Emacs";
      genericName = "Text Editor";
      comment = "Edit text with the Emacs daemon";
      exec = "${lib.getExe' pkgs.emacs-pgtk "emacsclient"} --create-frame %F";
      icon = "emacs";
      terminal = false;
      categories = [
        "Development"
        "TextEditor"
      ];
      mimeType = [
        "text/plain"
        "text/x-c"
        "text/x-c++"
        "text/x-java"
        "text/x-makefile"
      ];
      settings.StartupWMClass = "Emacsd";
    };

    # awww.service (modules/desktop.nix) が動いている間だけ壁紙を回す。
    # systemd.user.services.cycle_wallpaper = {
    #   Unit = {
    #     Description = "Cycle wallpaper with wlmstr";
    #     After = [ "awww.service" ];
    #   };
    #
    #   Service = {
    #     Type = "oneshot";
    #     ExecCondition = "${pkgs.systemd}/bin/systemctl --user is-active --quiet awww.service";
    #     ExecStart = lib.escapeShellArgs [
    #       (lib.getExe wlmstr)
    #       "next"
    #       "seq"
    #     ];
    #     # wlmstr は awww / mpvpaper を PATH から呼ぶ。
    #     Environment = [ "PATH=/etc/profiles/per-user/%u/bin:/run/current-system/sw/bin" ];
    #     StandardOutput = "journal";
    #     StandardError = "journal";
    #   };
    # };
    #
    # systemd.user.timers.cycle_wallpaper = {
    #   Unit.Description = "Cycle wallpaper every 15 minutes";
    #
    #   Timer = {
    #     OnCalendar = "*-*-* *:00,15,30,45:00";
    #     Persistent = false;
    #   };
    #
    #   Install.WantedBy = [ "timers.target" ];
    # };

    # GNOME セッション中だけ script/wallpaper_gnome.sh で壁紙を回す。
    # ログイン時 (GNOME Shell 起動時) にも 1 回切り替える。
    # systemd.user.services.cycle_wallpaper_gnome = {
    #   Unit = {
    #     Description = "Cycle GNOME wallpaper";
    #     After = [ "org.gnome.Shell@wayland.service" ];
    #   };
    #
    #   Service = {
    #     Type = "oneshot";
    #     ExecCondition = "${pkgs.systemd}/bin/systemctl --user is-active --quiet org.gnome.Shell@wayland.service";
    #     ExecStart = lib.escapeShellArgs [
    #       (lib.getExe pkgs.bash)
    #       "${dotfilesDir}/script/wallpaper_gnome.sh"
    #     ];
    #     # find / shuf / gsettings を PATH から呼ぶ。
    #     Environment = [ "PATH=/etc/profiles/per-user/%u/bin:/run/current-system/sw/bin" ];
    #     StandardOutput = "journal";
    #     StandardError = "journal";
    #   };
    #
    #   Install.WantedBy = [ "org.gnome.Shell@wayland.service" ];
    # };
    #
    # systemd.user.timers.cycle_wallpaper_gnome = {
    #   Unit.Description = "Cycle GNOME wallpaper every 15 minutes";
    #
    #   Timer = {
    #     OnCalendar = "*-*-* *:00,15,30,45:00";
    #     Persistent = false;
    #   };
    #
    #   Install.WantedBy = [ "timers.target" ];
    # };

    systemd.user.services.nix-profile-prune = {
      Unit.Description = "Expire old Nix and Home Manager profile generations";

      Service = {
        Type = "oneshot";
        ExecStart = lib.getExe nixProfilePrune;
        StandardOutput = "journal";
        StandardError = "journal";
      };
    };

    systemd.user.timers.nix-profile-prune = {
      Unit.Description = "Expire user profile generations before nightly Nix GC";

      Timer = {
        OnCalendar = "*-*-* 23:40:00";
        Persistent = true;
        Unit = "nix-profile-prune.service";
      };

      Install.WantedBy = [ "timers.target" ];
    };

    systemd.user.services.org-git-sync = {
      Unit = {
        Description = "Pull and commit changes in the org-mode repository";
        ConditionPathExists = "${config.home.homeDirectory}/org/.git";
      };

      Service = {
        Type = "oneshot";
        ExecStart = lib.getExe orgGitSync;
        StandardOutput = "journal";
        StandardError = "journal";
      };
    };

    systemd.user.timers.org-git-sync = {
      Unit.Description = "Synchronize the org-mode repository every 5 minutes";

      Timer = {
        OnBootSec = "1min";
        OnUnitActiveSec = "5min";
        Unit = "org-git-sync.service";
        Persistent = false;
      };

      Install.WantedBy = [ "timers.target" ];
    };
  };
}
