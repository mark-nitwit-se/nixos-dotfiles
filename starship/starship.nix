{ pkgs, home-manager, ... }:

{

	#      the standard path under ~/.config/ 
	#           to find the file       Where the file is located relative to this .nix file
	#                    |                             |

    xdg.configFile."starship.toml".source = ./starship.toml;

    programs.starship = {
        enable = true;
	enableFishIntegration = true;
    };
  
}
