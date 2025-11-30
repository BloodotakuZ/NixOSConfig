{ config, pkgs, ... }:

let
  deckyLoader = pkgs.stdenv.mkDerivation {
    pname = "decky-loader";
    version = "3.2.0";
    src = pkgs.fetchFromGitHub {
      owner = "SteamDeckHomebrew";
      repo = "decky-loader";
      rev = "v3.2.0";
      sha256 = "uYR9TXRXyzwc7WMeOw+9hzgWJKaNCGkIIud7CDusLfM=";
    };
    nativeBuildInputs = [ pkgs.nodejs pkgs.python3 pkgs.git ];
    installPhase = ''
      mkdir -p $out/share/decky-loader
      cp -r * $out/share/decky-loader/
    '';
    meta = with pkgs.lib; {
      description = "Decky Loader for Steam plugin loader";
      homepage = "https://github.com/SteamDeckHomebrew/decky-loader";
      license = licenses.gpl2;
    };
  };
in
{
  imports = [ ./hardware-configuration.nix ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.kernelPackages = pkgs.linuxPackages_latest;

  networking = {
    hostName = "scentia";
    networkmanager.enable = true;
    firewall.allowedUDPPorts = [ 55435 55436 55437 55438 55439 55440 55441 55442 55443 55444 55445 24000 ];
    firewall.allowedTCPPorts = [ 55435 55436 55437 55438 55439 55440 55441 55442 55443 55444 55445 ];
  };

  time.timeZone = "Europe/London";
  i18n.defaultLocale = "en_GB.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_GB.UTF-8";
    LC_IDENTIFICATION = "en_GB.UTF-8";
    LC_MEASUREMENT = "en_GB.UTF-8";
    LC_MONETARY = "en_GB.UTF-8";
    LC_NAME = "en_GB.UTF-8";
    LC_NUMERIC = "en_GB.UTF-8";
    LC_PAPER = "en_GB.UTF-8";
    LC_TELEPHONE = "en_GB.UTF-8";
    LC_TIME = "en_GB.UTF-8";
  };

  console.keyMap = "uk";

  services.udisks2.enable = true;
 
  services.xserver.enable = true;
  services.xserver.videoDrivers = [ "nvidia" ];
  services.xserver.xkb = {
    layout = "gb";
    variant = "";
  };

  programs.hyprland = {
    enable = true;
    withUWSM = false;
    xwayland.enable = true;
  };

  services.displayManager.sddm.enable = true;
  services.displayManager.autoLogin.enable = true;
  services.displayManager.autoLogin.user = "scentia";
  services.displayManager.defaultSession = "hyprland";

  hardware.nvidia = {
    package = pkgs.linuxPackages_latest.nvidiaPackages.latest;
    modesetting.enable = true;
    powerManagement.enable = true;
    powerManagement.finegrained = false;
    open = false;
    nvidiaSettings = true;
    nvidiaPersistenced = true;
  };

  # Removed manual systemd.services.nvidia-persistenced block

  hardware.nvidia-container-toolkit.enable = true;

  systemd.services.lactd = {
    description = "LACT daemon for GPU control";
    enable = true;
    serviceConfig = {
      ExecStart = "${pkgs.lact}/bin/lact daemon";
      Restart = "on-failure";
    };
    wantedBy = [ "multi-user.target" ];
  };

  virtualisation.podman.enable = true;

  services.pulseaudio.enable = false;
  security.rtkit.enable = true;

  services.pipewire = {
    enable = true;
    wireplumber.enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;

    wireplumber.extraConfig = {
      "10-bluetooth-codecs.conf" = {
        "monitor.bluez.properties" = {
          "bluez5.codecs" = [
            "sbc"
            "sbc_xq"
            "aac"
            "aptx"
            "aptx_hd"
            "ldac"
          ];
          "bluez5.enable-msbc" = true;
          "bluez5.enable-sbc-xq" = true;
        };
      };
    };
  };

  systemd.user.services.pipewire-patch = {
    description = "Restart PipeWire with Bluetooth codec support";
    after = [ "pipewire.service" ];
    wantedBy = [ "default.target" ];
    serviceConfig = {
      ExecStart = "${pkgs.systemd}/bin/systemctl --user restart pipewire pipewire-pulse wireplumber";
      Type = "oneshot";
    };
  };

  hardware.bluetooth.enable = true;
  services.blueman.enable = true;

  services.printing.enable = true;
  services.flatpak.enable = true;

  system.activationScripts.addFlathub = {
    text = ''
      if command -v flatpak >/dev/null 2>&1; then
        if ! flatpak remote-list | grep -q flathub; then
          flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
        fi
      fi
    '';
  };

  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-hyprland ];
    config.common.default = "*";
  };

  users.users.scentia = {
    isNormalUser = true;
    description = "Scentia";
    extraGroups = [ "networkmanager" "wheel" "docker" "video" ];
    packages = with pkgs; [ kdePackages.kate ];
  };

  environment.sessionVariables = {
    CUDA_HOME = "${pkgs.cudatoolkit}";
    LD_LIBRARY_PATH = "${pkgs.cudatoolkit}/lib:${pkgs.cudaPackages.cudnn}/lib";
  };

  environment.systemPackages = with pkgs; [
    unzip zip p7zip unrar peazip lact
    vim wget git bc appimage-run
    wineWowPackages.full heroic steam gamemode mangohud
    hyprland waybar kitty rofi networkmanagerapplet
    swaynotificationcenter wallust swww nwg-displays
    xfce.thunar xfce.thunar-archive-plugin gvfs
    grim slurp wl-clipboard xdg-utils jq libnotify
    wlogout distrobox podman flatpak
    gcc clang llvm rustc cargo go openjdk
    python3 nodejs ghc cabal-install
    ocaml dune_3 ruby php kotlin zig nim vlang
    cmake meson ninja gnumake pkg-config
    pavucontrol
    libGL libdrm wayland wayland-protocols
    vulkan-loader vulkan-tools vulkan-headers
    SDL2 mesa alsa-lib ffmpeg zlib libudev-zero
    libfreeaptx
    cudatoolkit pkgs.cudaPackages.cudnn
    obs-studio parsec-bin

    yad
    xdotool
    xorg.xwininfo

    deckyLoader
  ];

  fonts.packages = with pkgs; [
    font-awesome
    nerd-fonts.fira-code
    nerd-fonts.hack
    nerd-fonts.jetbrains-mono
  ];

  programs.thunar.enable = true;
  programs.firefox.enable = true;

  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = true;
  };

  systemd.user.services.decky-install = {
    description = "One-time Decky Loader installer";
    wantedBy = [ "default.target" ];
    serviceConfig = {
      Type = "oneshot";
      ExecStart = pkgs.writeShellScript "decky-install-once" ''
        FLAG="$HOME/.decky-installed"
        INSTALLER="${deckyLoader}/share/decky-loader/install_release.sh"

        if [ -f "$FLAG" ]; then
          echo "[Decky] Already installed, skipping."
          exit 0
        fi

        if [ -x "$INSTALLER" ]; then
          echo "[Decky] Running Decky installer..."
          "$INSTALLER" && touch "$FLAG"
        else
          echo "[Decky] No executable install script found."
        fi
      '';
    };
  };

  nixpkgs.config.allowUnfree = true;
  system.stateVersion = "25.05";
}
