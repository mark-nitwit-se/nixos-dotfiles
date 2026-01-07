{ config, pkgs, ... }:

let
  pinnedZoomPkgs = import (builtins.fetchTarball {
      url = "https://github.com/NixOS/nixpkgs/archive/0c19708cf035f50d28eb4b2b8e7a79d4dc52f6bb.tar.gz";
      sha256 = "0ngw2shvl24swam5pzhcs9hvbwrgzsbcdlhpvzqc7nfk8lc28sp3";
  }) {
    system = "x86_64-linux";
    config.allowUnfree = true;
  };

  pinnedZoom = pinnedZoomPkgs.zoom-us;
in
{
  # Home Manager needs a bit of information about you and the paths it should
  # manage.
  home.username = "mark";
  home.homeDirectory = "/home/mark";

  nixpkgs.config.allowUnfree = true;   

  # This value determines the Home Manager release that your configuration is
  # compatible with. This helps avoid breakage when a new Home Manager release
  # introduces backwards incompatible changes.
  #
  # You should not change this value, even if you update Home Manager. If you do
  # want to update the value, then make sure to first check the Home Manager
  # release notes.
  home.stateVersion = "24.05"; # Please read the comment before changing.

  # The home.packages option allows you to install Nix packages into your
  # environment.
  home.packages = with pkgs; [
    # Browsers
    vivaldi
    firefox
    librewolf
    chromium

    # Apps
    slack
    bitwarden
    kitty
    dropbox
    polychromatic
    
    # Programming
    cmake
    gnumake
    libtool
    gcc
    julia
    nodejs

    # Python
    python312
    # pkgs.python312Packages.conda

    # DB
    sqlite

    # Other
    yubioath-flutter
    office-code-pro
    w3m
    zotero_7
    mkdocs
    
    # zoom-us # broken screen sharing
    pinnedZoom     # use old version for now
    
  ];

  # Home Manager is pretty good at managing dotfiles. The primary way to manage
  # plain files is through 'home.file'.
  home.file = {
  };

  # Home Manager can also manage your environment variables through
  # 'home.sessionVariables'. These will be explicitly sourced when using a
  # shell provided by Home Manager. If you don't want to manage your shell
  # through Home Manager then you have to manually source 'hm-session-vars.sh'
  # located at either
  #
  #  ~/.nix-profile/etc/profile.d/hm-session-vars.sh
  #
  # or
  #
  #  ~/.local/state/nix/profiles/profile/etc/profile.d/hm-session-vars.sh
  #
  # or
  #
  #  /etc/profiles/per-user/mark/etc/profile.d/hm-session-vars.sh
  #
  home.sessionVariables = {
    EDITOR = "emacs";
  };

  programs.git = {
    enable = true;
    userName = "Mark Dixon";
    userEmail = "mark@nitwit.se";
  };

  programs.fish.enable = true;

  programs.emacs = {
    enable = true;
    package = pkgs.emacs30-gtk3;
  };

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;
}
