{self, inputs, ...}: {
  flake.nixosModules.nixosFW12Configuration  = { config, pkgs, lib, ... }: {
    imports =
      [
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

    hardware.bluetooth.enable = true;
    hardware.bluetooth.powerOnBoot = true;
    hardware.graphics = {
      enable = true;
    };

    boot.loader.systemd-boot.enable = false;
    boot.loader.grub = {
    enable = true;
    device = "nodev";
    efiSupport = true;
    useOSProber = true;
    };
    boot.loader.efi.canTouchEfiVariables = true;

    boot.kernelPackages = pkgs.linuxPackages_latest;
    nix.settings.experimental-features = [ "nix-command" "flakes" ];

    networking.hostName = "nixosFW12";

    networking.networkmanager.enable = true;
    networking.networkmanager.plugins = with pkgs; [
    networkmanager-openvpn
    networkmanager-openconnect
    networkmanager-l2tp
    ];
    programs.nm-applet.enable = true;

    time.timeZone = "America/Chicago";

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

    services.xserver.enable = true;

    services.displayManager.sddm.enable = true;
    services.desktopManager.plasma6.enable = true;

    services.displayManager.defaultSession = lib.mkForce "niri";
    
    services.tailscale.enable = true;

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

    services.xserver.xkb = {
      layout = "us";
      variant = "";
    };

    services.printing.enable = true;

    services.pulseaudio.enable = false;
    security.rtkit.enable = true;
    services.pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;

    };

    users.users."sabrin" = {
      isNormalUser = true;
      description = "Sabrin";
      extraGroups = [ "networkmanager" "wheel" ];
      packages = with pkgs; [
        kdePackages.kate
      ];
    };

    programs.steam.enable = true;
    programs.nix-ld.enable = true;
    nixpkgs.config.allowUnfree = true;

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
  
    # This value determines the NixOS release from which the default
    # settings for stateful data, like file locations and database versions
    # on your system were taken. It‘s perfectly fine and recommended to leave
    # this value at the release version of the first install of this system.
    # Before changing this value read the documentation for this option
    # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
    system.stateVersion = "26.05"; # Did you read the comment?
    };
}
