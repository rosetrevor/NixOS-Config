# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, pkgs, ... }:

{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
    ];

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  boot.kernelParams = [
    # "video=DP-1:2560x1440@60"
    "video=DP-1:3840x2160@60"
  ];

  networking = {
    hostName = "trevbawt"; # Define your hostname.
    hosts = {
      "127.0.0.1" = [
        "radarr.local.lan"
        "sonarr.local.lan"
        "prowlarr.local.lan"
        "jellyfin.local.lan"
      ];
    };
    networkmanager.enable = true;
    firewall = {
      enable = true;
      allowedTCPPorts = [ 8085 53 443 3389 ];
      allowedUDPPorts = [ 53 ];
    };
  };

  # Set your time zone.
  time.timeZone = "America/Los_Angeles";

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

  hardware.bluetooth.enable = true;

  # Enable the X11 windowing system.
  services.xserver.enable = true;

  # Enable the GNOME Desktop Environment.
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = false;

  # Remap caps lock
  services.keyd = {
    enable = true;
    keyboards = {
      default = {
        ids = [ "*" ];  # Apply to all keybs
	settings = {
	  main = {
	    # Overload with control when held, esc when tapped
	    capslock = "overload(control, esc)";
	    # To just make it escape
	    # capslock = "esc"
	  };
	};
      };
    };
  };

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
    jack.enable = true;

    # use the example session manager (no others are packaged yet so this is enabled by default,
    # no need to redefine it in your config for now)
    #media-session.enable = true;
  };

  # Enable touchpad support (enabled default in most desktopManager).
  # services.xserver.libinput.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.trevbawt = {
    isNormalUser = true;
    description = "trevbawt";
    extraGroups = [ "networkmanager" "wheel" "docker" ];
    packages = with pkgs; [
      hyprshot
      hyprlock
      hyprpaper
      hypridle
      pavucontrol
      blueman
      tmux
      ripgrep
    ];
  };
  programs.zsh.enable = true;
  users.users.trevbawt.shell = pkgs.zsh;

  fonts.packages = with pkgs; [
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-color-emoji
    liberation_ttf
    fira-code
    fira-code-symbols
    mplus-outline-fonts.githubRelease
    dina-font
    proggyfonts
    font-awesome
  ];

  # Enable automatic login for the user.
  services.displayManager.autoLogin.enable = true;
  services.displayManager.autoLogin.user = "trevbawt";

  # Workaround for GNOME autologin: https://github.com/NixOS/nixpkgs/issues/103746#issuecomment-945091229
  systemd.services."getty@tty1".enable = false;
  systemd.services."autovt@tty1".enable = false;

  # Hyprland config
  programs.hyprland.enable = true;

  programs.steam.enable = true;

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # My package specific setups
  services.xrdp.enable = true;
  services.xrdp.defaultWindowManager = "${pkgs.icewm}/bin/icewm";

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    vim
    wget
    xrdp
    git
    waybar
    (waybar.overrideAttrs (oldAttrs: {
        mesonFlags = oldAttrs.mesonFlags ++ [ "-Dexperimental=true" ];
      })
    )
    dunst
    libnotify
    awww
    kitty
    neovim
    zig
    # jellyfin
    # jellyfin-web
    # jellyfin-ffmpeg
    # mullvad-vpn
    wofi
    psmisc
    btop
    pyright
    sops
  ];
  environment.variables = {
    EDITOR = "nvim";
  };

  xdg.portal.enable = true;
  xdg.portal.extraPortals = [ pkgs.xdg-desktop-portal-gtk ];

  # Letting nixflix manage vpn
  # services.mullvad-vpn.enable = false;
  # services.mullvad-vpn.package = pkgs.mullvad-vpn;
  
  virtualisation.docker.enable = true;

  sops = {
    defaultSopsFile = ./.secrets.yaml;
    defaultSopsFormat = "yaml";
    age.keyFile = "/home/trevbawt/.config/sops/age/keys.txt";
    secrets = {
      "sonarr/api_key" = { neededForUsers = true; };
      "sonarr/password" = { neededForUsers = true; };
      "radarr/api_key" = { neededForUsers = true; };
      "radarr/password" = { neededForUsers = true; };
      "prowlarr/api_key" = { neededForUsers = true; };
      "prowlarr/password" = { neededForUsers = true; };
      "sabnzbd/api_key" = { neededForUsers = true; };
      "jellyfin/admin_password" = { neededForUsers = true; };
      "jellyfin/api_key" = { neededForUsers = true; };
      "wireguard/conf" = { };
      "qbittorrent/password_hash" = { 
        neededForUsers = true; 
	owner = "trevbawt";
      };
    };
  };
  
  nixflix = {
    enable = true;
    mediaDir = "/data/media";
    stateDir = "/data/.state";
    nginx = {
      enable = true;
      domain = "local.lan";
    };
    postgres.enable = false;

    radarr = {
      enable = true;
      config = {
        apiKey = {_secret = config.sops.secrets."radarr/api_key".path;};
	hostConfig.authenticationMethod = "external";
	hostConfig.username = "trevbawt";
	hostConfig.password = {_secret = config.sops.secrets."radarr/password".path;};
      };
    };

    sonarr = {
      enable = true;
      config = {
        apiKey = {_secret = config.sops.secrets."sonarr/api_key".path;};
	hostConfig.authenticationMethod = "external";
	hostConfig.username = "trevbawt";
	hostConfig.password = {_secret = config.sops.secrets."sonarr/password".path;};
      };
    };

    prowlarr = {
      enable = true;
      config = {
        apiKey = {_secret = config.sops.secrets."prowlarr/api_key".path;};
	hostConfig.authenticationMethod = "external";
	hostConfig.username = "trevbawt";
	hostConfig.password = {_secret = config.sops.secrets."prowlarr/password".path;};
      };
    };

    jellyfin = {
      enable = true;
      apiKey = {_secret = config.sops.secrets."jellyfin/api_key".path;};
      users.admin = {
        policy.isAdministrator = true;
        password = {_secret = config.sops.secrets."jellyfin/admin_password".path;};
      };
    };

    vpn = {
      enable = true;
      wgConfFile = config.sops.secrets."wireguard/conf".path;
      accessibleFrom = [ "192.168.1.0/24" ];
    };
  };
  # Warning: This might need to be commented out on first rebuild
  systemd.services.jellyfin-system-config = {
    serviceConfig = {
      ExecStart = [ "" "${pkgs.coreutils}/bin/true" ];
    };
  };

  services.qbittorrent = {
    enable = true;
    webuiPort = 8080;
    openFirewall = true;
    user = "trevbawt";
    group = "media";


    serverConfig = {
      Preferences = {
        "Downloads\\SavePath" = "/data/media/downloads";
	"Downloads\\ScanDirs" = "/data/media/downloads/monitored";
	"WebUI\\CSRFProtection" = false;
	"WebUI\\HostHeaderValidation" = false;
	"WebUI\\Address" = "0.0.0.0";
	"Session\\NetworkInterface" = "wg0";
	"Session\\NetworkInterfaceName" = "wg0";
	"WebUI\\Username" = "trevbawt";
	# "WebUI\\Password_PBKDF2" = "";
	"WebUI\\Password_PBKDF2" = { _secret = config.sops.secrets."qbittorrent/password_hash".path; };

	# "WebUI\\MaxAuthFailCount" = 999;
	"WebUI\\AuthSubnetWhitelistEnabled" = true;
	"WebUI\\AuthSubnetWhitelist" = "192.168.1.0/24, 192.168.15.0/24, 127.0.0.1";

	"WebUI\\LocalHostName" = "127.0.0.1";
      };
    };
  };
  systemd.services.qbittorrent = {
    # after = [ "netns-wg.service" "wireguard-wg.service" ];
    # bindsTo = [ "netns-wg.service" ];
    serviceConfig = {
      # RestrictAddressFamilies = [ "AF_INET" "AF_INET6" "AF_UNIX" ];
      NetworkNamespacePath = "/var/run/netns/wg";
    };
  };
  # systemd.services.qbittorrent-namespace-bridge = {
  #   description = "Bridge host port 8080 into nixflix VPN namespace";
  #   after = [ "qbittorrent.service" ];
  #   wantedBy = [ "multi-user.target" ];
  #   serviceConfig = {
  #     # ExecStart = "${pkgs.iproute2}/bin/ip netns exec wg ${pkgs.socat}/bin/socat TCP-LISTEN:8080,fork,reuseaddr TCP:127.0.0.1:8080";
  #     # ExecStart = "${pkgs.socat}/bin/socat TCP-LISTEN:8081,fork,reuseaddr TCP:127.0.0.1:8080";
  #     # ExecStart = "${pkgs.socat}/bin/socat TCP-LISTEN:8081,fork,reuseaddr EXEC:\"${pkgs.util-linux}/bin/nsenter --net=/var/run/netns/wg ${pkgs.socat}/bin/socat - TCP:127.0.0.1:8080\",pty";
  #     # ExecStart = "${pkgs.socat}/bin/socat TCP-LISTEN:8081,fork,reuseaddr TCP:127.0.0.1:8080";
  #     # NetworkNamespacePath = "/var/run/netns/wg";
  #     # ExecStart = "${pkgs.iproute2}/bin/ip netns exec wg ${pkgs.socat}/bin/socat TCP-LISTEN:8081,fork,reuseaddr TCP:127.0.0.1:8080";
  #     ExecStart = "${pkgs.iproute2}/bin/ip netns exec wg ${pkgs.socat}/bin/socat TCP-LISTEN:8080,fork,reuseaddr TCP:127.0.0.1:8080";
  #     Restart = "always";
  #   };
  # };
    # 1. Listen for host browser requests on port 8081
  systemd.sockets.qbittorrent-namespace-bridge = {
    description = "Host listener socket for qBittorrent Proxy";
    listenStreams = [ "8081" ];
    wantedBy = [ "sockets.target" ];
  };

  # 2. Automatically pick up the socket stream and pass it directly inside the wg namespace
  systemd.services.qbittorrent-namespace-bridge = {
    description = "Bridge host port 8081 into nixflix VPN namespace";
    requires = [ "qbittorrent-namespace-bridge.socket" "qbittorrent.service" ];
    after = [ "qbittorrent-namespace-bridge.socket" "qbittorrent.service" ];
    
    serviceConfig = {
      # Use systemd's native binary to proxy the socket connection to qBittorrent's 8080
      ExecStart = "${pkgs.systemd}/lib/systemd/systemd-socket-proxyd 127.0.0.1:8080";
      
      # Tell systemd to drop the connection point inside the wg namespace
      NetworkNamespacePath = "/var/run/netns/wg";
      Restart = "on-failure";
    };
  };

  # services.nginx.virtualHosts."qbit.local.lan" = {
  #   locations."/" = {
  #     proxyPass = "http://127.0.0.1:8080";
  #     proxyWebsockets = true;
  #   };
  # };
  # services.nginx.virtualHosts."local.lan" = {
  #   # Listen on HTTP explicitly
  #   # listen = [ { addr = "0.0.0.0"; port = 80; } ];
  #   locations."/qbit/" = {
  #     proxyPass = "http://127.0.0";
  #     proxyWebsockets = true;
  #     # Pass host headers so qBittorrent understands the proxy source
  #     extraConfig = ''
  #       proxy_set_header Host $host;
  #       proxy_set_header X-Real-IP $remote_addr;
  #     '';
  #   };
  # };


  # services.sabnzbd = {
  #   enable = true;
  #   openFirewall = true;
  #   configFile = config.sops.secrets."sabnzbd/api_key".path;
  # };
  # systemd.services.sabnzbd = {
  #   serviceConfig = {
  #     NetworkNamespacePath = "/run/netns/wg";
  #     WorkingDirectory = "/data/.state/sabnzbd";
  #     # Type = pkgs.lib.mkForce "forking";

  #     ExecStart = pkgs.lib.mkForce "${pkgs.sabnzbd}/bin/sabnzbd --browser 0 --server 0.0.0.0:8080 --config-file /data/.state/sabnzbd/sabnzbd.ini";
  #     ExecStartPre = "${pkgs.coreutils}/bin/sleep 5";
  #   };
  # };

  # This didn't work, disabling for now
  # services.nginx = {
  #   enable = true;
  #   virtualHosts."localhost" = {
  #     listen = [ { addr = "0.0.0.0"; port = 8080; } ];
  #     
  #     # Mirror the reverse proxy paths nixflix expects
  #     locations."/sonarr" = {
  #       proxyPass = "http://127.0.0.1:8989";
  #       proxyWebsockets = true;
  #     };
  #     locations."/prowlarr" = {
  #       proxyPass = "http://127.0.0.1:9696";
  #       proxyWebsockets = true;
  #     };
  #     locations."/jellyfin" = {
  #       proxyPass = "http://127.0.0.1:8096";
  #       proxyWebsockets = true;
  #     };
  #   };
  # };
  
  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  services.openssh = {
      enable = true;
      openFirewall = true;
  };

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "25.05"; # Did you read the comment?
  
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
}
