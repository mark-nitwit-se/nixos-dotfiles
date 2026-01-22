{ pkgs, inputs, config, ... }:
{
  # Import Noctalia Home Manager module
  imports = [
    inputs.noctalia.homeModules.default
  ];

  # Configure Noctalia Shell
  programs.noctalia-shell = {
    enable = true;
    
    settings = {
      # Basic settings
      general = {
        # No avatar image as requested
        avatarImage = "";
      };
      
      # Location for weather, etc.
      location = {
        name = "Stockholm, Sweden";
        # You can customize these later:
        # use12hourFormat = false;
        # useFahrenheit = false;
      };
      
      # Use default Noctalia settings for everything else
      # You can customize via the GUI settings panel later
    };
  };

  # Auto-start Noctalia shell when Niri starts
  # Using XDG autostart desktop entry
  xdg.configFile."autostart/noctalia-shell.desktop".text = ''
    [Desktop Entry]
    Type=Application
    Name=Noctalia Shell
    Exec=noctalia-shell
    X-GNOME-Autostart-enabled=true
  '';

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
        gaps 8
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
