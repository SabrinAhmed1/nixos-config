{self, inputs, ...}: {
  flake.nixosModules.nixosFW12Configuration  = { config, pkgs, lib, ... }: {
    imports =
      [ # Include the results of the hardware scan.
        self.nixosModules.nixosFW12Hardware
        self.nixosModules.niri
        self.nixosModules.kitty
        self.nixosModules.bitwarden
        self.nixosModules.krita
        self.nixosModules.firefox
        self.nixosModules.vscode
        self.nixosModules.xournalpp
        self.nixosModules.vesktop
      ];

    # Enable Bluetooth support and power it on at boot
    hardware.bluetooth.enable = true;
    hardware.bluetooth.powerOnBoot = true;
    hardware.graphics = {
      enable = true;
    };

    # Bootloader (Grub)
    boot.loader.systemd-boot.enable = false;
    boot.loader.grub = {
    enable = true;
    device = "nodev";
    efiSupport = true;
    useOSProber = true; # Automatically scans Windows and other Linux distros
    };
    boot.loader.efi.canTouchEfiVariables = true;

    # Use latest kernel.
    boot.kernelPackages = pkgs.linuxPackages_latest;
    nix.settings.experimental-features = [ "nix-command" "flakes" ];

    networking.hostName = "nixosFW12"; # Define your hostname.

    # Enable networking and VPN
    networking.networkmanager.enable = true;
    networking.networkmanager.plugins = with pkgs; [
    networkmanager-openvpn
    networkmanager-openconnect
    networkmanager-l2tp
    ];
    programs.nm-applet.enable = true;

    # Set your time zone.
    time.timeZone = "America/Chicago";

    # Select internationalisation properties.
    i18n.defaultLocale = "en_US.UTF-8";

    i18n.extraLocaleSettings = {
      LC_ADDRESS = "en_US.UTF-8";
      LC_IDENTIFICATION = "en_US.UTF-8";
      LC_MEASUREMENT = "en_US.UTF-8";
      LC_MONETARY = "en_US.UTF-8";
      LC_NAME = "en_US.UTF-8";
      LC_NUMERIC = "en_US.UTF-8";
      LC_PAPER = "en_US.UTF-8";
      LC_TELEPHONE = "en_US.UTF-8";
      LC_TIME = "en_US.UTF-8";
    };

    # Enable the X11 windowing system.
    # You can disable this if you're only using the Wayland session.
    services.xserver.enable = true;

    # Enable the KDE Plasma Desktop Environment.
    services.displayManager.sddm.enable = true;
    services.desktopManager.plasma6.enable = true;

    # Set Niri as default environment
    services.displayManager.defaultSession = lib.mkForce "niri";
    
    # Enable Tailscale
    services.tailscale.enable = true;

    # Stay awake when the lid is closed (battery, AC and docked)
    services.logind.settings.Login = {
      HandleLidSwitch = "ignore";
      HandleLidSwitchExternalPower = "ignore";
      HandleLidSwitchDocked = "ignore";
    };

    # Monthly automatic update. First flake-lock-update bumps flake.lock in
    # this repo (as sabrin, so the file stays yours), then nixos-upgrade
    # builds the result as the default for the next boot (no live switch).
    system.autoUpgrade = {
      enable = true;
      flake = "/home/sabrin/nixos-config#nixosFW12";
      operation = "boot";
      dates = "monthly";
      persistent = true; # run at next boot if the laptop was off at the time
      randomizedDelaySec = "45min";
    };
    systemd.services.flake-lock-update = {
      description = "Update flake.lock in ~/nixos-config";
      wants = [ "network-online.target" ];
      after = [ "network-online.target" ];
      serviceConfig = {
        Type = "oneshot";
        User = "sabrin";
        WorkingDirectory = "/home/sabrin/nixos-config";
      };
      path = [ config.nix.package pkgs.git ];
      script = "nix flake update";
    };
    systemd.services.nixos-upgrade = {
      requires = [ "flake-lock-update.service" ];
      after = [ "flake-lock-update.service" ];
    };

    # Weekly cleanup: delete system generations older than 30 days (the
    # current one is always kept), then any store paths nothing uses anymore.
    nix.gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 30d";
    };
    nix.optimise.automatic = true; # hard-link identical files in the store

    # Framework 12 tablet mode.
    boot.initrd.kernelModules = [ "pinctrl_tigerlake" ];
    hardware.sensor.iio.enable = true;

    
    # Configure keymap in X11
    services.xserver.xkb = {
      layout = "us";
      variant = "";
    };

    # Enable CUPS to print documents.
    services.printing.enable = true;

    # Enable sound with pipewire.
    services.pulseaudio.enable = false;
    security.rtkit.enable = true;
    services.pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
      # If you want to use JACK applications, uncomment this
      #jack.enable = true;

      # use the example session manager (no others are packaged yet so this is enabled by default,
      # no need to redefine it in your config for now)
      #media-session.enable = true;
    };

    # Enable touchpad support (enabled default in most desktopManager).
    # services.xserver.libinput.enable = true;

    # Define a user account. Don't forget to set a password with ‘passwd’.
    users.users."sabrin" = {
      isNormalUser = true;
      description = "Sabrin";
      extraGroups = [ "networkmanager" "wheel" ];
      packages = with pkgs; [
        kdePackages.kate
      #  thunderbird
      ];
    };

    # Allow programs
    programs.steam.enable = true;
    programs.nix-ld.enable = true;
    # Allow unfree packages
    nixpkgs.config.allowUnfree = true;

    # Installed packages
    environment.systemPackages = with pkgs; [
      pkgs.modrinth-app
      pkgs.kdePackages.qtsensors
      everforest-gtk-theme
      discord
      pkgs.mpv
      pkgs.kdePackages.bluedevil
      pkgs.code-cursor
      git
      tealdeer
      xclip
      bat
      claude-code
      self.packages.${pkgs.stdenv.hostPlatform.system}.myNoctalia
      wvkbd
      iio-niri
      nwg-look
      localsend
      google-chrome
      pkgs.zoom-us
    ];
  

    # Some programs need SUID wrappers, can be configured further or are
    # started in user sessions.
    # programs.mtr.enable = true;
    # programs.gnupg.agent = {
    #   enable = true;
    #   enableSSHSupport = true;
    # };

    # List services that you want to enable:

    # Enable the OpenSSH daemon.
    # services.openssh.enable = true;

    # Open ports in the firewall.
    # networking.firewall.allowedTCPPorts = [ ... ];
    # networking.firewall.allowedUDPPorts = [ ... ];
    # Or disable the firewall altogether.
    # networking.firewall.enable = false;

    # This value determines the NixOS release from which the default
    # settings for stateful data, like file locations and database versions
    # on your system were taken. It‘s perfectly fine and recommended to leave
    # this value at the release version of the first install of this system.
    # Before changing this value read the documentation for this option
    # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
    system.stateVersion = "26.05"; # Did you read the comment?
    };
}
