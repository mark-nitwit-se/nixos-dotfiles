{ config, pkgs, inputs, ... }:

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
    inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default
    firefox
    chromium

    # Apps
    slack
    bitwarden-desktop
    kitty
    dropbox
    polychromatic

    # Idle detection + lock screen
    swayidle
    swaylock  # fallback for automatic locking (Noctalia's lock only works from its menu)

    # Wayland utilities
    wl-clipboard  # wl-copy/wl-paste for clipboard
    libnotify     # notify-send for notifications

    # Unix-y tools:
    btop
    ripgrep
    fd
    curl
    less
    tldr
    grc
    exiftool
    ispell
    jq
    fswatch
    tmux
    tmuxPlugins.nord

    # File management
    tree
    zip
    xz
    unzip
    unrar
    p7zip
    gdu  # cli disk usage tool
    
    # Programming
    claude-code
    opencode
    cmake
    gnumake
    libtool
    gcc
    julia-bin
    nodejs
    pnpm
    gh

    z3

    uv # python package manager
    # Python
    # Python packages - using withPackages approach for a coherent environment
    # This ensures all packages use the same Python interpreter and dependencies are resolved correctly
    (python312.withPackages (p: with p; [
      # Documentation packages
      # pymdown-extensions
      # mkdocs-material
      # mkdocs-material-extensions
      
      # Development and utilities
      tree-sitter-python
      #requests
      #flake8
      
      # Development tools
      # pytest
      #black
      #isort
      
      #z3-solver # companion to z3
    ]))
    
    # DB
    sqlite

    # Other
    yubioath-flutter
    office-code-pro
    notmuch # for emacs
    w3m
    zotero
    mkdocs

    
    # zoom-us # broken screen sharing
    pinnedZoom     # use old version for now
    
  ];

  # Home Manager is pretty good at managing dotfiles. The primary way to manage
  # plain files is through 'home.file'.
  home.file = {
    ".claude/settings.json".text = builtins.toJSON {
      autoUpdaterStatus = "disabled";
    };
    ".config/fuzzel/fuzzel.ini".text = ''
      [main]
      font=MesloLGS Nerd Font Mono:size=14
      terminal=wezterm
      width=40
      layer=overlay

      [colors]
      background=2e3440ff
      text=eceff4ff
      match=88c0d0ff
      selection=4c566aff
      selection-text=eceff4ff
      selection-match=8fbcbbff
      border=5e81acff
    '';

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
    BROWSER = "zen";
  };
  
  # Set Zen as default browser
  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "text/html" = "zen.desktop";
      "x-scheme-handler/http" = "zen.desktop";
      "x-scheme-handler/https" = "zen.desktop";
      "x-scheme-handler/about" = "zen.desktop";
      "x-scheme-handler/unknown" = "zen.desktop";
    };
  };

  programs.git = {
    enable = true;
    settings.user = {
      name = "Mark Dixon";
      email = "mark@nitwit.se";
    };
  };

  programs.fish =  {
    enable = true;
    shellAliases = {
      python = "/etc/profiles/per-user/$USER/bin/python";  # also fine
    };
  
    interactiveShellInit = ''
            set fish_greeting # Disable greeting
            fish_add_path $HOME/.npm-global/bin
            fish_add_path $HOME/.local/bin
            fish_add_path /etc/profiles/per-user/$USER/bin/
    '';
    plugins = [
      # Enable a plugin (here grc for colorized command output) from nixpkgs
      { name = "grc"; src = pkgs.fishPlugins.grc.src; }
      # Manually packaging and enable a plugin
      {
        name = "z";
        src = pkgs.fetchFromGitHub {
          owner = "jethrokuan";
          repo = "z";
          rev = "e0e1b9dfdba362f8ab1ae8c1afc7ccf62b89f7eb";
          sha256 = "0dbnir6jbwjpjalz14snzd3cgdysgcs3raznsijd6savad3qhijc";
        };
      }
    ];
  };


  #programs.emacs = {
  #  enable = true;
  #  package = pkgs.emacs; #30-gtk3;
  #};

  programs.tmux = {
    enable = true;
    clock24 = true;
    mouse = true;
    terminal = "tmux-256color";
    historyLimit = 100000;

    plugins = with pkgs.tmuxPlugins;
      [
        nord
        better-mouse-mode
        yank
        
        # These two need to be at the end
        {
          plugin = resurrect;  # Restore sessions
          extraConfig = ''
            set -g @resurrect-capture-pane-contents 'on'
          '';
        }        
        {
          plugin = continuum;  # Auto-save sessions
          extraConfig = ''
            set -g @continuum-restore 'on'
            set -g @continuum-boot 'on'
            set -g @continuum-save-interval '10'
            # set -g status-right 'Continuum status: #{continuum_status}
          '';
        }
      ];
    
    extraConfig = "
    # used for less common options, intelligently combines if defined in multiple places.

      set -g default-terminal 'tmux-256color'
      set -ag terminal-overrides ',xterm-256color:RGB'
      bind-key C-b last-window

      # Emacs key bindings in tmux command prompt (prefix + :) are better than
      # vi keys, even for vim users
      set -g status-keys emacs

      # Start windows at 1 instead of 0
      set -g base-index 1

      # Terminal title settings
      set -g set-titles on
      set -g set-titles-string '#S / #W'


      # Status bar at top
      set-option -g status-position top
      #set -Fg 'status-format[0]' '#{status-format[1]}'
      #set -g 'status-format[0]' ''
      #set -g status 1
  ";
  }; 

  programs.wezterm = {
    enable = true;
    extraConfig = ''
      local config = wezterm.config_builder()
      config.font_size = 15.0
      config.font = wezterm.font('MesloLGS Nerd Font Mono')
      config.color_scheme = 'nord'
      config.window_background_opacity = 1
      config.audible_bell = 'Disabled'
      config.front_end = 'WebGpu'
      config.hide_tab_bar_if_only_one_tab = true
      config.warn_about_missing_glyphs = false
      
      -- Enable native Wayland support for proper clipboard integration
      config.enable_wayland = true
      
      -- No client-side decorations for tiling WM
      config.window_decorations = 'NONE'
      
      -- No padding needed with Niri
      config.window_padding = {
        left = 0,
        right = 0,
        top = 0,
        bottom = 0,
      }
      
      config.keys = {
        {key="Enter", mods="SHIFT", action=wezterm.action{SendString="\x1b\r"}},
      }
      return config
    '';
  };

  # NOTE: If imports are failing - don't forget to add them to git!
  imports = [
    #./packages/fish/fish.nix
    ./starship/starship.nix
    #./packages/git/git.nix
    #./packages/syncthing/syncthing.nix
    #./packages/alacritty/alacritty.nix
    ./emacs/emacs.nix
    ./niri/niri.nix
  ];
  
  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;
}
