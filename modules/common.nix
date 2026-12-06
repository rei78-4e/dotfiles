{ pkgs, config, userName, ... }:
let
  # 環境ごとに home から導出する。パスを直書きしない。
  dotfilesFlake = "${config.users.users.${userName}.home}/dotfiles";
in
{
  # TERM と違い、任意の環境変数は明示的に許可しないと SSH セッションへ
  # 引き継がれない。Neovim などが端末の light/dark 判定に利用する。
  services.openssh.settings = {
    AcceptEnv = [ "TERM_BACKGROUND" ];
    PasswordAuthentication = false;
    KbdInteractiveAuthentication = false;
  };

  environment.systemPackages = with pkgs; [
    git
    curl
    wget
    vim
    neovim
    ripgrep
    fd
    fzf
    eza
    bat
    gh
    nodejs
    zip
    unzip
    python3
    util-linux
  ];

  security.sudo.wheelNeedsPassword = true;

  programs.appimage = {
    enable = true;
    binfmt = true;
  };

  programs.vivid = {
    enable = true;
    theme = "rose-pine-dawn";
  };

  programs.nh = {
    enable = true;
    flake = dotfilesFlake;
    clean.enable = true; # nh clean as a systemd timer
    clean.extraArgs = "--keep-since 4d --keep 3";
  };

  # `nh os` は NH_OS_FLAKE を NH_FLAKE より優先する。両方 export しておくと、
  # 古いログインセッションが残した古い NH_FLAKE があっても nh os は壊れない。
  environment.variables.NH_OS_FLAKE = dotfilesFlake;

  services.tailscale.enable = true;
  services.resolved.enable = true;
  networking.networkmanager.dns = "systemd-resolved";

  programs.fish.interactiveShellInit = ''
    set -gx LS_COLORS (${pkgs.vivid}/bin/vivid generate rose-pine-dawn)
  '';
}
