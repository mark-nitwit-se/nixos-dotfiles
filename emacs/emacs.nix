{ pkgs, home-manager, ... }:
{

  home.packages = with pkgs; [
    (emacs30.override { 
      withNativeCompilation = true; # Temporary fix due to security change in MacOS 15.4
                                     # See: https://github.com/NixOS/nixpkgs/issues/395169
    })
  ];

  #home.packages = with pkgs; [
  #  emacs30
  #];
  
  #home.file.".emacs.d".source = ./;
  home.file.".emacs.d/init.el".source = ./init.el;
  home.file.".emacs.d/bootstrap.el".source = ./bootstrap.el;
  home.file.".emacs.d/config.org".source = ./config.org;

}
