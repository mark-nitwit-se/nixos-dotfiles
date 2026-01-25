# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{ config, lib, pkgs, inputs, ... }:

{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
      inputs.home-manager.nixosModules.default
    ];

  # Use the systemd-boot EFI boot loader.
  #boot.loader.systemd-boot.enable = true;
  #boot.loader.efi.canTouchEfiVariables = true;
  
  # Boot loader config for configuration.nix:
  boot.loader.grub = {
    enable = true;
    zfsSupport = true;
    efiSupport = true;
    efiInstallAsRemovable = true;
    mirroredBoots = [
      { devices = [ "nodev" ]; path = "/boot"; }
    ];
  };

  # Kernel parameters for better DisplayPort/Thunderbolt display support
  # Note: Removed video=DP-2:e as it interferes with proper link training
  boot.kernelParams = [ ];

  # i915 module options for better DisplayPort detection
  boot.kernelModules = [ "i915" ];
  boot.extraModprobeConfig = ''
    options i915 enable_dp_mst=1 enable_fbc=1 enable_psr=0 reset=2
  '';

  fileSystems."/" = {
    device = "zpool/root";
    fsType = "zfs";
  };

  fileSystems."/nix" = {
    device = "zpool/nix";
    fsType = "zfs";
  };

  fileSystems."/var" = {
    device = "zpool/var";
    fsType = "zfs";
  };

  fileSystems."/home" = {
    device = "zpool/home";
    fsType = "zfs";
  };

  fileSystems."/boot" = {
    device = "/dev/disk/by-uuid/1A60-D047";
    fsType = "vfat";
  };

  swapDevices = [ ];


  # Use nix flakes
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  nixpkgs.config.allowUnfree = true;   

  networking.hostName = "nixos"; # Define your hostname.
  networking.hostId = "ef1fae6c";
  # Pick only one of the below networking options.
  #networking.wireless.networks = {
  #  Nitwit = {
  #    pskRaw = "17e79af8212568e3f715f441fa011d74c360ab3f8e398a460f24e333d6100441";
  #  };
  #};

  networking.networkmanager.enable = true;  # Easiest to use and most distros use this by default.

  # Set your time zone.
  time.timeZone = "Europe/Stockholm";

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_GB.UTF-8";
  console = {
    font = "Lat2-Terminus16";
    keyMap = "sv-latin1";
    # useXkbConfig = true; # use xkb.options in tty.
  };

  # Enable the X11 windowing system.
  services.xserver.enable = true;
  services.xserver.videoDrivers = [ "modesetting" ];  # Intel-only (Thinkpad 490)
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;

  # Enable Niri compositor (alongside Gnome)
  programs.niri.enable = true;
  
  # Ensure both GNOME and Niri sessions are available in GDM
  services.displayManager.sessionPackages = [ pkgs.gnome-session.sessions ];

  # To disable installing GNOME's suite of applications
  # and only be left with GNOME shell.
  services.gnome.core-apps.enable = false;
  services.gnome.core-developer-tools.enable = false;
  services.gnome.games.enable = false;
  environment.gnome.excludePackages = with pkgs; [ gnome-tour gnome-user-docs ];


  #hardware.opengl = {
  #  enable = true;
  #  #driSupport = true;
  #  driSupport32Bit = true;
  #};
  hardware.graphics.enable = true;
  hardware.graphics.enable32Bit = true;

  # Enable Bluetooth for Noctalia features
  hardware.bluetooth.enable = true;
  hardware.bluetooth.powerOnBoot = true;

  # Thinkpad 490 has Intel-only graphics (no NVIDIA GPU)
  # All NVIDIA configuration disabled for this hardware

  # Intel hardware video acceleration
  hardware.graphics.extraPackages = with pkgs; [
    intel-media-driver    # VAAPI for Intel (broadwell+)
    intel-vaapi-driver    # Older VAAPI driver (fallback)
  ];
  #hardware.graphics.extraPackages = [
  #   pkgs.nvidia-vaapi-driver
  #];

  # Tell Electron / Chrome apps not to fight Wayland
  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";
  };

  # Configure keymap in X11
  # services.xserver.xkb.layout = "us";
  # services.xserver.xkb.options = "eurosign:e,caps:escape";

  # Enable CUPS to print documents.
  # services.printing.enable = true;

  # Enable sound.
  # hardware.pulseaudio.enable = true;
  # OR
  services.pipewire = {
    enable = true;
    pulse.enable = true;
  };

  # Enable touchpad support (enabled default in most desktopManager).
  # services.libinput.enable = true;

  services.tailscale.enable = true;

  services.syncthing = {
    enable = true;
    openDefaultPorts = true;
    dataDir = "/home/mark";
    configDir = "/home/mark/.config/syncthing";
    user = "mark";
    group = "users";
    settings = {
      gui = {
        user = "mark";
        # Set password via Syncthing web UI (http://127.0.0.1:8384)
      };
      # devices = {
      #   "Marks-MacBook-Pro-3.local" = { id = "FBU7XKQ"; };
      #   "linuxserver-syncthing-1" = { id = "XYLB3L6"; };
      # };
      # folders = {
      #  "Sync" = {         # Name of folder in Syncthing, also the folder ID
      #    path = "/home/mark/Sync";    # Which folder to add to Syncthing
      #    devices = [ "Marks-MacBook-Pro-3.local" "linuxserver-syncthing-1" ];      # Which devices to share the folder with
      #  };
      # };
    };
  };

  # Enable power management
  powerManagement.enable = true;
  powerManagement.powertop.enable = false; # Let TLP handle power management

  # Enable UPower for battery monitoring (needed by Noctalia)
  services.upower.enable = true;

  # Lid close and power button behavior
  services.logind.settings.Login = {
    HandleLidSwitch = "suspend";              # Suspend when lid closed
    HandleLidSwitchExternalPower = "suspend"; # Also suspend on AC (security)
    HandleLidSwitchDocked = "ignore";         # Don't suspend if external monitor connected
    HandlePowerKey = "suspend";               # Power button = suspend
    IdleAction = "suspend";
    IdleActionSec = "15min";
  };

  services.power-profiles-daemon.enable = false; # Disable GNOMEs power management
  services.system76-scheduler.settings.cfsProfiles.enable = true; # Better scheduling for CPU cycles - thanks System76!!!

  # Themald prevents CPU oveheating
  services.thermald.enable = true;

  # TLP power management - ThinkPad T490 optimized settings
  services.tlp = {
      enable = true;
      settings = {
        # CPU governor: let the kernel pick the best frequencies
        CPU_SCALING_GOVERNOR_ON_AC = "powersave";
        CPU_SCALING_GOVERNOR_ON_BAT = "powersave";

        # Energy/Performance policy: balanced approach
        CPU_ENERGY_PERF_POLICY_ON_AC = "balance_performance";
        CPU_ENERGY_PERF_POLICY_ON_BAT = "balance_power";

        # Enable turbo boost for responsive performance
        CPU_BOOST_ON_AC = 1;
        CPU_BOOST_ON_BAT = 1;

        # Allow full CPU performance range
        CPU_MIN_PERF_ON_AC = 0;
        CPU_MAX_PERF_ON_AC = 100;
        CPU_MIN_PERF_ON_BAT = 0;
        CPU_MAX_PERF_ON_BAT = 100;

        # Battery charge thresholds
        # START: Battery charges when BELOW this level
        # STOP: Battery stops charging at this level
        # (Set to full charge - battery already has 600+ cycles at 84% health)
        START_CHARGE_THRESH_BAT0 = 95;
        STOP_CHARGE_THRESH_BAT0 = 100;

        # Runtime power management for all devices
        RUNTIME_PM_ON_AC = "auto";
        RUNTIME_PM_ON_BAT = "auto";
      };
  };

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.mark = {
    isNormalUser = true;
    extraGroups = [ "wheel" "video" ]; # wheel for sudo, video for camera access
    packages = with pkgs; [
      # useful unix commands
      unzip
      tree
    ];
  };
  
  home-manager = {
    extraSpecialArgs = { inherit inputs; };
    users = {
      "mark" = import ./home.nix;
    };
  };

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    # emacs # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
    # nvidia-vaapi-driver  # NVIDIA disabled
    # libva-vdpau-driver   # NVIDIA disabled
    # libvdpau-va-gl       # NVIDIA disabled
    libva
    libva-utils
    pciutils
    wget
    xdg-desktop-portal
    gnomeExtensions.paperwm
    fishPlugins.done
    fishPlugins.fzf-fish
    fishPlugins.forgit
    fishPlugins.hydro
    fzf
    fishPlugins.grc
    grc
    fuzzel  # Wayland app launcher
  ];


  programs.fish.enable = true;
  programs.bash = {
    interactiveShellInit = ''
      if [[ $(${pkgs.procps}/bin/ps --no-header --pid=$PPID --format=comm) != "fish" && -z ''${BASH_EXECUTION_STRING} ]]
      then
        shopt -q login_shell && LOGIN_OPTION='--login' || LOGIN_OPTION=""
        exec ${pkgs.fish}/bin/fish $LOGIN_OPTION
      fi
    '';
  };


  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  hardware.openrazer.enable = true;
  hardware.openrazer.users = ["mark"];

  # Enable Thunderbolt support (for LG UltraFine 4K)
  services.hardware.bolt.enable = true;

  # List services that you want to enable:

  # Yubikey
  services.udev.packages = [
    pkgs.yubikey-personalization
  ];
  # Enable smart card mode (CCID) of yubikey:
  services.pcscd.enable = true;
  
  # Enable the OpenSSH daemon.
  services.openssh.enable = true;


  fonts.packages = [
    pkgs.office-code-pro
    pkgs.julia-mono
    pkgs.nerd-fonts.meslo-lg
    pkgs.nerd-fonts._0xproto
    pkgs.nerd-fonts.droid-sans-mono
  ];
  
  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # Copy the NixOS configuration file and link it from the resulting system
  # (/run/current-system/configuration.nix). This is useful in case you
  # accidentally delete configuration.nix.
  # system.copySystemConfiguration = true;

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "24.05"; # Did you read the comment?

}



