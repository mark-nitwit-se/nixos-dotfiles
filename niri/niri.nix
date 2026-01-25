{ pkgs, inputs, config, ... }:
{
  # Import Noctalia Home Manager module
  imports = [
    inputs.noctalia.homeModules.default
  ];

  # Idle and lock management
  # Use loginctl to trigger Noctalia's lock screen
  # Suspend: logind handles system suspend (lid close, long idle, power button)
  services.swayidle = {
    enable = true;
    events = {
      # Lock before sleep (triggered by logind suspend)
      before-sleep = "noctalia-shell ipc call lockScreen lock";
      lock = "noctalia-shell ipc call lockScreen lock";
    };
    timeouts = [
      # Lock screen after 5 minutes of idle
      { timeout = 300; command = "noctalia-shell ipc call lockScreen lock"; }
    ];
  };

  # Configure Noctalia Shell
  programs.noctalia-shell = {
    enable = true;
    systemd.enable = true;  # Use systemd instead of XDG autostart

    # Enable official plugins
    plugins = {
      version = 1;
      sources = [
        {
          enabled = true;
          name = "Official Noctalia Plugins";
          url = "https://github.com/noctalia-dev/noctalia-plugins";
        }
      ];
      states = {
        catwalk = {
          enabled = true;
          sourceUrl = "https://github.com/noctalia-dev/noctalia-plugins";
        };
        tailscale = {
          enabled = true;
          sourceUrl = "https://github.com/noctalia-dev/noctalia-plugins";
        };
      };
    };

    # Plugin-specific settings
    pluginSettings = {
      catwalk = {
        minimumThreshold = 25;  # Only animate when CPU > 25% (default is 5%)
      };
      tailscale = {
        showIpAddress = false;
        showPeerCount = true;
        hideDisconnected = true;
      };
    };

    settings = {
      general = {
        avatarImage = "";
        lockOnSuspend = true;
        scaleRatio = 1.2;  # 120% interface scaling
      };

      location = {
        name = "Stockholm, Sweden";
        use12hourFormat = false;
        useFahrenheit = false;
      };

      colorSchemes = {
        predefinedScheme = "Nord";
        darkMode = true;
        useWallpaperColors = false;
      };

      bar = {
        position = "top";
        density = "comfortable";
        floating = false;
        marginVertical = 0;
        marginHorizontal = 0;
        outerCorners = false;
        backgroundOpacity = 0.93;
        widgets = {
          left = [
            { id = "Launcher"; }
            { id = "Clock"; }
            { id = "SystemMonitor"; }
            { id = "ActiveWindow"; }
            { id = "MediaMini"; }
          ];
          center = [
            { id = "Workspace"; }
            { id = "plugin:catwalk"; }
          ];
          right = [
            { id = "Tray"; }
            { id = "NotificationHistory"; }
            { id = "plugin:tailscale"; }
            { id = "Network"; }
            { id = "Battery"; }
            { id = "Volume"; }
            { id = "Brightness"; }
            { id = "ControlCenter"; }
          ];
        };
      };

      notifications = {
        enabled = true;
        location = "top_right";
      };
    };
  };

  # Set PAM config for Noctalia lock screen (use system login PAM)
  home.sessionVariables.NOCTALIA_PAM_CONFIG = "login";

  # You can add Niri-specific configuration here later
  # For now, Niri will use its defaults from configuration.nix
  
  # Niri configuration file (KDL format)
  xdg.configFile."niri/config.kdl" = {
    force = true;
    text = ''
      input {
        keyboard {
          xkb {
            layout "se"
          }
          numlock
        }
        
        touchpad {
          tap
        }
      }
      
      output "eDP-1" {
        scale 1.0
      }
      
      layout {
        gaps 6
        center-focused-column "never"
        
        preset-column-widths {
          proportion 0.33333
          proportion 0.5
          proportion 0.66667
        }
        
        default-column-width { proportion 0.5; }
        
        focus-ring {
          width 2
          active-color "#4c566a"
          inactive-color "#d8dee9"
        }
        
        border {
          off
        }
      }
      
      screenshot-path "~/Pictures/Screenshots/Screenshot from %Y-%m-%d %H-%M-%S.png"
      
      binds {
        Mod+H { show-hotkey-overlay; }
        Mod+T { spawn "wezterm"; }
        Mod+Q { close-window; }
        Mod+O { toggle-overview; }
        Mod+Space { spawn "fuzzel"; }
        Mod+L { spawn "noctalia-shell" "ipc" "call" "lockScreen" "lock"; }
        
        Mod+Left  { focus-column-left; }
        Mod+Down  { focus-window-down; }
        Mod+Up    { focus-window-up; }
        Mod+Right { focus-column-right; }
        
        Mod+Ctrl+Left  { move-column-left; }
        Mod+Ctrl+Down  { move-window-down; }
        Mod+Ctrl+Up    { move-window-up; }
        Mod+Ctrl+Right { move-column-right; }
        
        Mod+Page_Up   { focus-workspace-up; }
        Mod+Page_Down { focus-workspace-down; }
        Mod+Ctrl+Page_Up   { move-column-to-workspace-up; }
        Mod+Ctrl+Page_Down { move-column-to-workspace-down; }
        
        Mod+1 { focus-workspace 1; }
        Mod+2 { focus-workspace 2; }
        Mod+3 { focus-workspace 3; }
        Mod+4 { focus-workspace 4; }
        Mod+5 { focus-workspace 5; }
        Mod+6 { focus-workspace 6; }
        Mod+7 { focus-workspace 7; }
        Mod+8 { focus-workspace 8; }
        Mod+9 { focus-workspace 9; }
        
        Mod+R { switch-preset-column-width; }
        Mod+F { maximize-column; }
        Mod+Shift+F { fullscreen-window; }
        Mod+C { center-column; }
        
        Print { screenshot; }
        
        Mod+Shift+E { quit; }
      }
    '';
  };
}
