{ pkgs, home-manager, ... }:
{
  programs.emacs = {
    enable = true;
    package = pkgs.emacs30-pgtk.override {
      withNativeCompilation = true;
    };
  };

  services.emacs = {
    enable = true;
    defaultEditor = true;
    startWithUserSession = "graphical";
  };

  home.file.".emacs.d/init.el".source = ./init.el;
  home.file.".emacs.d/bootstrap.el".source = ./bootstrap.el;
  home.file.".emacs.d/config.org".source = ./config.org;
}
