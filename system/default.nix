{ inputs, config, lib, pkgs, ... }:

{
  imports = [
    ./modules/ly.nix
    ./modules/age.nix
    ./modules/virtualisation.nix
  ];

  boot.kernelPackages = pkgs.linuxPackages_zen;

  #Bootloader
  boot.loader.efi.canTouchEfiVariables = true;
  #limine boot
  boot.loader = {
    timeout = 3;
    limine = {
      enable = true;
      maxGenerations = 10;
      style.wallpaperStyle = "centered";
      style.wallpapers = lib.filesystem.listFilesRecursive ../assets/limine;
    };
  };

  time.timeZone = "Asia/Almaty";
  i18n.defaultLocale = "en_US.UTF-8";

  # Pipewire & Bluetooth
  security.rtkit.enable = true;
    services.pipewire = {
      enable = true; # if not already enabled
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
    };

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };

  services.pipewire.wireplumber.extraConfig."10-bluez" = {
    "monitor.bluez.properties" = {
	"bluez5.enable-sbc-xq" = true;
	"bluez5.enable-msbc" = true;
	"bluez5.enable-hw-volume" = true;
	"bluez5.roles" = [
	  "hsp_hs"
          "hsp_ag"
          "hfp_hf"
          "hfp_ag"
        ];
     };
  };

  xdg.portal = {
    enable = true;
    wlr.enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-wlr ];
    config.common.default = [ "wlr" "gtk" ];
  };
  systemd.user.services.xdg-desktop-portal-wlr.path = [ pkgs.fuzzel pkgs.slurp ];
  
  users.users.astosolo = {
    isNormalUser = true;
    extraGroups = [ "wheel" "networkmanager" "uinput" "input" "gamemode" ];
    packages = with pkgs; [
      tree
    ];
  };

  networking.networkmanager.insertNameservers = [ "1.1.1.1" "1.0.0.1" ];
  networking.networkmanager.dns = "none";

  networking.networkmanager.ensureProfiles = {
    environmentFiles = [ config.age.secrets.wifi.path ];

    profiles = {
      home = {
        connection = { id = "home"; type = "wifi"; };
        wifi = { ssid = "Static_Bloom"; mode = "infrastructure"; };
        wifi-security = { key-mgmt = "wpa-psk"; psk = "$WIFI_HOME_PSK"; };
      };

      phone = {
        connection = { id = "phone"; type = "wifi"; };
        wifi = { ssid = "Pixel_2061"; mode = "infrastructure"; };
        wifi-security = { key-mgmt = "wpa-psk"; psk = "$WIFI_PHONE_PSK"; };
      };
    };
  };

  services.gnome.gnome-keyring.enable = true;
  security.pam.services.ly.enableGnomeKeyring = true; 

  programs.fish.enable = true;
  users.extraUsers.astosolo = {
    shell = pkgs.fish;
  };

  programs.mango.enable = true;
  programs.dconf.enable = true;
  services.cloudflare-warp.enable = true;

  programs.thunar.enable = true;
  services.tumbler.enable = true;
  services.gvfs.enable = true;

  services.hardware.openrgb.enable = true;

  hardware.opentabletdriver.enable = true;
  hardware.uinput.enable = true;
  systemd.user.services.opentabletdriver.unitConfig.ConditionEnvironment = lib.mkForce [ ];

  programs.gamemode = {
    enable = true;
    settings.general.renice = 10;
  };

  programs.gamescope.enable = true;
  
  programs.steam = {
    enable = true;
    package = pkgs.steamWithMillennium;
  };

  programs.appimage = {
    enable = true;
    binfmt = true;
    package = pkgs.appimage-run.override {
      extraPkgs = pkgs: with pkgs; [ icu openssl curl zlib ];
    };
  };

  nixpkgs.config.permittedInsecurePackages = [
    "clion-2026.2.4.1"
  ];

  environment.systemPackages = with pkgs; [ 
    vim
    wget
    git
    kitty
    firefox
    ntfs3g
    disko
    efibootmgr

    ffmpegthumbnailer
    webp-pixbuf-loader
    (writeTextDir "share/thumbnailers/audio-cover.thumbnailer" ''
      [Thumbnailer Entry]
      TryExec=ffmpegthumbnailer
      Exec=ffmpegthumbnailer -i %i -o %o -s %s -m
      MimeType=audio/flac;audio/x-flac;audio/mpeg;audio/ogg;audio/mp4;audio/x-m4a;
    '')

    inputs.agenix.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];

  fonts.packages = with pkgs; [
    corefonts
    nerd-fonts.jetbrains-mono

    (runCommand "tabler-icons-font" {
      src = fetchzip {
        url = "https://registry.npmjs.org/@tabler/icons-webfont/-/icons-webfont-3.49.0.tgz";
        hash = "sha256-LGqMm1HfC3qp3K/h2NbsOg4Dudgy4WMsllkLXvSIJjs=";
      };
    } ''
      install -Dm644 $src/dist/fonts/tabler-icons.ttf \
        $out/share/fonts/truetype/tabler-icons.ttf
    '')
  ];

  nix.gc.automatic = true;
  nix.gc.dates = "weekly";
  nix.gc.options = "--delete-older-than 7d";

  nixpkgs.config.allowUnfree = true;
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  system.stateVersion = "26.11";

}
