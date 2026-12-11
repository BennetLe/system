{
  lib,
  pkgs,
  config,
  inputs,
  vars,
  ...
}: let
  terminal = pkgs.${vars.terminal};
in {
  imports =
    (import ../modules/editors)
    ++ (import ../modules/themes);

  boot = {
    kernelPackages = pkgs.linuxPackages_latest;
    extraModprobeConfig = ''
      install algif_aead /bin/false
    '';
  };

  users.users.${vars.user} = {
    isNormalUser = true;
    description = "Bennet";
    extraGroups = [
      "networkmanager"
      "wheel"
      "audio"
      "plugdev"
      "dialout"
      "input"
      "libvirtd"
      "kvm"
      "video"
      "audio"
      "lp"
      "scanner"
      "docker"
      "disk"
      "adbusers"
      "wireshark"
      "podman"
      "elephant"
      "render"
    ];
    shell = pkgs.fish;
    useDefaultShell = true;
  };

  users.groups = {
    wireshark = {};
    elephant = {};
  };

  users.defaultUserShell = pkgs.fish;

  time.timeZone = "Europe/Berlin";
  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "de_DE.UTF-8";
    LC_IDENTIFICATION = "de_DE.UTF-8";
    LC_MEASUREMENT = "de_DE.UTF-8";
    LC_MONETARY = "de_DE.UTF-8";
    LC_NAME = "de_DE.UTF-8";
    LC_NUMERIC = "de_DE.UTF-8";
    LC_PAPER = "de_DE.UTF-8";
    LC_TELEPHONE = "de_DE.UTF-8";
    LC_TIME = "de_DE.UTF-8";
  };

  console.keyMap = "us";

  security = {
    rtkit.enable = true;
    pam = {
      services = {
        # kde = {
        #   allowNullPassword = true;
        # };
      };
    };
  };

  fonts.packages = with pkgs; [
    carlito # NixOS
    vegur # NixOS
    source-code-pro
    jetbrains-mono
    font-awesome # Icons
    corefonts # MS
    noto-fonts # Google + Unicode
    noto-fonts-cjk-sans
    noto-fonts-cjk-serif
    noto-fonts-color-emoji
    cascadia-code
    nerd-fonts.fira-code
    nerd-fonts.droid-sans-mono
  ];

  environment = {
    etc = {
      "resolv.conf".text = lib.mkForce "nameserver 127.0.0.1\n";
    };
    pathsToLink = [
      "/share"
    ];
    variables = {
      TERMINAL = "${vars.terminal}";
      EDITOR = "${vars.editor}";
      VISUAL = "${vars.editor}";
    };
    sessionVariables = {
      NXIOS_OZONE_WL = "1";
      STEAM_EXTRA_COMPAT_TOOLS_PATH = "/home/bennet/.steam/root/compatibilitytools.d";
    };
    systemPackages = with pkgs; [
      # Pentesting
      (wordlists.override {
        lists = with pkgs; [
          nmap
          rockyou
          seclists
          # wfuzz — broken on python 3.14 (pkg_resources removed)
        ];
      })
      nmap
      seclists
      rockyou
      gobuster
      mitmproxy
      metasploit
      nuclei
      bettercap
      socat
      exploitdb
      whatweb
      cewl
      wifite2
      aircrack-ng
      airgorah
      hashcat
      masscan
      # routersploit # broken
      social-engineer-toolkit
      sqlmap
      thc-hydra
      thc-ipv6
      # yersinia
      arp-scan
      cherrytree
      responder
      rustscan
      amass
      subfinder
      # theHarvester
      # zaproxy
      nikto
      ffuf
      feroxbuster
      # wfuzz # currently broken
      john
      johnny
      medusa
      crunch
      tcpdump
      ncrack
      kismet
      radare2
      # pwndbg
      binutils
      checksec
      pwntools
      ropgadget
      volatility3
      binwalk
      foremost
      exiftool
      yara
      steghide
      stegseek
      tor
      openssl
      sslscan
      testssl
      httpx
      maltego
      sshuttle
      sherlock
      wpscan
      netexec
      villain
      zap
      username-anarchy
      armitage
      mdk4
      wirelesstools

      # Reverse
      jadx
      # cutter

      # Game Dev
      # godot

      vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
      wget
      keepassxc
      git
      gh
      neovim
      zsh
      nushell
      kitty
      hyprland
      libnotify
      awww
      rofi
      networkmanagerapplet
      pavucontrol
      playerctl
      imagemagick
      nomacs
      alsa-utils
      spotify
      fastfetch
      dbus
      wmctrl
      jre8
      jdk17
      obsidian
      cascadia-code
      freetype
      winetricks
      wineWow64Packages.waylandFull
      wineWow64Packages.full
      wofi
      hyprlock
      hypridle
      hyprpaper
      grim
      slurp
      lazygit
      rust-analyzer
      tree
      xsettingsd
      usbutils
      discord
      vesktop
      android-tools
      openvpn
      networkmanager-openvpn
      openresolv
      networkmanager
      via
      gtypist
      dotool
      jq
      bat
      strawberry
      p7zip
      qFlipper
      hyprshot
      satty
      iproute2
      spice-vdagent
      spice
      desmume
      jetbrains.idea
      jdt-language-server
      waydroid
      burpsuite
      anki-bin
      nextcloud-client
      mangohud
      quickemu
      gvfs
      nemo-with-extensions
      go-mtpfs
      android-file-transfer
      vlc
      qbittorrent
      scrcpy
      wireplumber
      gnome-keyring
      seahorse
      tmux
      # stirling-pdf
      mousai
      textpieces
      easyeffects
      headsetcontrol
      ferdium
      switcheroo
      onlyoffice-desktopeditors
      python313
      lzip
      moonlight-qt
      eww
      wl-clipboard
      coreutils
      killall
      zinit
      oh-my-posh
      fzf
      zoxide
      thunderbird
      uv
      zimfw
      fd
      nixfmt
      htop
      nix-alien
      icu76
      inputs.hyprland-qtutils.packages."${pkgs.stdenv.hostPlatform.system}".default
      kdePackages.kcalc
      kdePackages.kate
      # kdePackages.kwallet-pam
      xwayland
      # (callPackage ./../pkgs/sddm-astronaut-theme.nix {
      #   theme = "astronaut";
      # })
      hyprpolkitagent
      libreoffice
      hyphenDicts.de_DE
      gimp-with-plugins
      # darktable
      numlockx
      lsof
      appimage-run
      texliveFull
      brave
      gnupg
      gocryptfs
      unzip
      gnumake
      solaar
      nixd
      patchelf
      gcc
      # protonmail-bridge-gui
      seahorse
      libsForQt5.qtstyleplugin-kvantum
      kdePackages.qtstyleplugin-kvantum
      nssmdns
      eza
      imagemagick
      ueberzugpp
      ffmpeg-full
      rustc
      cargo
      gparted
      lazydocker
      xh
      bacon
      cargo-info
      fselect
      delta
      wiki-tui
      just
      mask
      mprocs
      presenterm
      wireguard-tools
      hoppscotch
      proton-vpn
      spicetify-cli
      pulseaudio
      nix-index
      papirus-icon-theme
      inetutils
      # rpi-imager
      gnome-disk-utility
      keymapp
      signal-desktop
      # anytype
      kdePackages.kleopatra
      nitrokey-app2
      qimgv
      saleae-logic-2
      opencode
      hyprlauncher
      darktable
      siril
      linuxPackages.usbip
      # inputs.noctalia.packages.${pkgs.stdenv.hostPlatform.system}.default
      # noctalia-shell
      hyprsunset
      xclicker
      floorp-bin
      claude-code
      docker-sbx
      zed-editor
      exfatprogs
      grc
      ansifilter
      dig
      firefox
      libxslt
      odin
      ols
      gajim
      mariadb.client
      mysql-shell
      jujutsu
      wl-freeze
      libxml2
      nodejs_22
      vulkan-tools
      meld
      dust
      xwayland-satellite
      nix-search-tv
      inputs.agenix.packages.${pkgs.stdenv.hostPlatform.system}.default
      gammastep
      librepcb
      kdePackages.umbrello
      eloquent
      arduino-ide
      vscode
      mqttx
      halloy
      cachix
      krita
      picocom
    ];
  };

  programs = {
    ausweisapp = {
      enable = true;
      openFirewall = true;
    };
    thunar.enable = true;
    proxychains = {
      enable = true;
      proxies = {
        zap = {
          enable = true;
          type = "http";
          host = "127.0.0.1";
          port = 8080;
        };
      };
    };
    fish = {
      enable = true;
    };
    nix-ld = {
      enable = true;
      libraries = with pkgs; [
        stdenv.cc.cc.lib
        zlib
        libdrm
        numactl
        elfutils
        ncurses
      ];
    };
    ssh.startAgent = false;
    gnupg.agent = {
      enable = true;
      enableSSHSupport = true;
    };
    localsend = {
      enable = true;
      openFirewall = true;
    };
    yazi = {
      enable = true;
    };
    ghidra = {
      enable = true;
      gdb = true;
      package = pkgs.ghidra.withExtensions (p:
        with p; [
          ret-sync
        ]);
    };
    dconf.enable = true;
    chromium.enable = true;
    wireshark = {
      enable = true;
      package = pkgs.wireshark;
    };
    hyprland = {
      enable = true;
      withUWSM = true;
    };
    niri.enable = true;
    virt-manager.enable = true;
    zsh.enable = true;
    steam = {
      enable = true;
      protontricks.enable = true;
      remotePlay.openFirewall = true;
      gamescopeSession.enable = true;
      localNetworkGameTransfers.openFirewall = true;
      package = pkgs.steam.override {
        # extraArgs = "-pipewire-dmabuf";
        extraArgs = "-pipewire";
        extraEnv = {
          QT_QPA_PLATFORM = "xcb";
          SDL_VIDEODRIVER = "x11";
        };
        extraLibraries = pkgs:
          with pkgs; [
            libsm
            libice
            openssl
          ];
      };
    };
    gamescope = {
      enable = true;
      args = [
        "--backend sdl"
      ];
      package = pkgs.gamescope.overrideAttrs (_: {
        NIX_CFLAGS_COMPILE = ["-fno-fast-math"];
      });
    };
    gamemode.enable = true;
    # neovim.defaultEditor = true;
    # uwsm = {
    #   enable = true;
    #   waylandCompositors = {
    #     hyprland = {
    #       prettyName = "Hyprland";
    #       comment = "Hyprland compositor manager by UWSM";
    #     };
    #   };
    # };
    direnv.enable = true;
    noctalia = {
      enable = true;
      recommendedServices.enable = true;
    };
  };

  hardware = {
    saleae-logic.enable = true;
    keyboard = {
      zsa.enable = true;
      qmk.enable = true;
    };
    flipperzero.enable = true;
    graphics = {
      enable = true;
      enable32Bit = true;
    };
    bluetooth = {
      enable = true;
      powerOnBoot = true;
      settings = {
        General = {
          Name = "Hello";
          ControllerMode = "dual";
          FastConnectable = "true";
          Experimental = "true";
        };
        Policy = {
          AutoEnable = "true";
        };
      };
    };
    enableAllFirmware = true;
  };

  services = {
    dnsmasq = {
      enable = true;
      resolveLocalQueries = false; # keep: we manage resolv.conf ourselves
      settings = {
        port = 53;
        listen-address = "127.0.0.1";
        bind-interfaces = true;
        no-resolv = true;
        no-hosts = true;
        addn-hosts = "/var/lib/dnsmasq/htb-hosts"; # unchanged, runtime-editable
        local = "/htb/";
        server = [
          "127.0.0.53" # resolved stub → VPN-aware routing (Proton/AdGuard)
          "/tailcd4427.ts.net/100.100.100.100" # MagicDNS
          "/lan/192.168.178.150" # Home Assistant DNS (LAN)
          "/lan/100.84.167.89" # Home Assistant DNS (tailnet, when away)
          "/100.in-addr.arpa/100.100.100.100" # optional: reverse lookups for tailnet IPs
        ];
      };
    };
    upower.enable = true;
    pcscd = {
      enable = true;
    };
    gnome.gnome-keyring.enable = true;
    xserver.videoDrivers = ["amdgpu"];
    printing = {
      enable = true;
      drivers = with pkgs; [
        gutenprint
        hplip
        splix
        # canon-cups-ufr2
        ijs
      ];
    };
    avahi = {
      enable = true;
      nssmdns4 = true;
      nssmdns6 = true;
      openFirewall = true;
      publish = {
        enable = true;
        userServices = true;
      };
    };
    resolved = {
      enable = true;
      settings.Resolve = {
        DNSSEC = "false"; # was services.resolved.dnssec
        FallbackDNS = []; # was services.resolved.fallbackDns
      };
    };
    libinput.enable = true;

    displayManager = {
      defaultSession = "hyprland-uwsm";
      gdm = {
        enable = true;
      };
    };

    # desktopManager.plasma6.enable = true;
    xserver = {
      enable = true;
      xkb.layout = "us";
      xkb.variant = "";
      displayManager = {
        setupCommands = ''
          xrandr --output DP-1 --primary --auto
        '';
        # gdm = {
        #   enable = true;
        #   wayland = true;
        # };
      };
    };

    blueman.enable = true;
    pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
      # If you want to use JACK applications, uncomment this
      jack.enable = true;
    };
    devmon.enable = true;
    gvfs.enable = true;
    udisks2.enable = true;
    flatpak.enable = true;

    udev = {
      enable = true;
      packages = with pkgs; [
        via
        vial
        qmk-udev-rules
        logitech-udev-rules
        game-devices-udev-rules
        zsa-udev-rules
        nitrokey-udev-rules
        platformio-core
        openocd
      ];
      extraRules = ''
        # CMSIS-DAP for microbit
        ACTION!="add|change", GOTO="microbit_rules_end"
        SUBSYSTEM=="usb", ATTR{idVendor}=="0d28", ATTR{idProduct}=="0204", TAG+="uaccess"
        LABEL="microbit_rules_end"

        # ESP32-S2-DevKitC-1
        ACTION!="add|change", GOTO="esp32-s2-devkitc-1_end"
        SUBSYSTEM=="usb", ATTR{idVendor}=="10c4", ATTR{idProduct}=="ea60", TAG+="uaccess"
        LABEL="esp32-s2-devkitc-1_end"

        # OnePlus
        ACTION!="add|change", GOTO="oneplus_rules_end"
        SUBSYSTEM=="usb", ATTR{idVendor}=="22d9", ATTR{idProduct}=="2769", MODE="0666", TAG+="uaccess"
        LABEL="oneplus_rules_end"

        # Nuphy Gem80
        ACTION!="add|change", GOTO="nuphy_rules_end"
        SUBSYSTEM=="usb", ATTR{idVendor}=="19f5", ATTR{idProduct}=="3275", TAG+="uaccess"
        LABEL="nuphy_rules_end"

        # Flipper Zero
        ACTION!="add|change", GOTO="flipper_rules_end"
        #Flipper Zero serial port
        SUBSYSTEMS=="usb", ATTRS{idVendor}=="0483", ATTRS{idProduct}=="5740", TAG+="uaccess", GROUP="dialout"
        #Flipper Zero DFU
        SUBSYSTEMS=="usb", ATTRS{idVendor}=="0483", ATTRS{idProduct}=="df11", ATTRS{manufacturer}=="STMicroelectronics", TAG+="uaccess", GROUP="dialout"
        #Flipper ESP32s2 BlackMagic
        SUBSYSTEMS=="usb", ATTRS{idVendor}=="303a", ATTRS{idProduct}=="40??", ATTRS{manufacturer}=="Flipper Devices Inc.", TAG+="uaccess", GROUP="dialout"
        #Flipper U2F
        SUBSYSTEMS=="usb", ATTRS{idVendor}=="0483", ATTRS{idProduct}=="5741", ATTRS{manufacturer}=="Flipper Devices Inc.", ENV{ID_SECURITY_TOKEN}="1"
        SUBSYSTEMS=="usb", ATTRS{idVendor}=="1a86", ATTRS{idProduct}=="7523", TAG+="uaccess"
        LABEL="flipper_rules_end"

        # Vial Universal rule
        KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{serial}=="*vial:f64c2b3c*", MODE="0660", GROUP="users", TAG+="uaccess", TAG+="udev-acl"

        # Via rule
        KERNEL=="hidraw*", SUBSYSTEM=="hidraw", MODE="0660", GROUP="users", TAG+="uaccess", TAG+="udev-acl"

        # Cidooo V21 Pro rule
        ACTION!="add|change", GOTO="cidooo_rules_end"
        SUBSYSTEM=="usb", ATTRS{idVendor}=="320f", ATTRS{idProduct}=="5055", MODE="0666", TAG+="uaccess"
        LABEL="cidooo_rules_end"

        # Solaar
        KERNEL=="uinput", GROUP="input", MODE="0660"
      '';
    };
  };

  nix = {
    settings = {
      trusted-users = [
        "root"
        "bennet"
      ];
      auto-optimise-store = true;
      substituters = [
      ];
      trusted-public-keys = [
      ];
      extra-substituters = ["https://cache.forall.systems"];
      extra-trusted-public-keys = [
        "cache.forall.systems:5PmD7QO4MSF8YgyRZtkSGXRDo96H3bybIf2SsQh8ScI="
      ];
    };
    # gc = {
    #   automatic = true;
    #   dates = "weekly";
    #   options = "--delete-older-than 14d";
    # };
    registry.nixpkgs.flake = inputs.nixpkgs;
    extraOptions = ''
      experimental-features = nix-command flakes
      keep-outputs          = true
      keep-derivations      = true
    '';
  };
  nixpkgs = {
    config = {
      android_sdk.accept_license = true;
      allowUnfree = true;
      permittedInsecurePackages = [
        "dotnet-runtime-7.0.20"
        "electron-40.10.5" # TODO: remove once vesktop releases with electron 43
      ];
    };

    overlays = [
      inputs.nix-alien.overlays.default
    ];
  };

  system = {
    stateVersion = "24.05";
    # fixed printer
    # nssDatabases.hosts = ["resolve [!UNAVAIL=return]"];
    nssDatabases.hosts = lib.mkForce [
      "mymachines"
      "mdns_minimal [NOTFOUND=return]"
      "files"
      "myhostname"
      "dns"
    ];
  };

  xdg = {
    mime = {
      defaultApplications = {
        "x-scheme-handler/http" = "floorp.desktop";
      };
    };
    portal = {
      enable = true;
      extraPortals = with pkgs; [
        xdg-desktop-portal-hyprland
        xdg-desktop-portal-wlr
        # xdg-desktop-portal-gtk
      ];
      config.common."org.freedesktop.impl.portal.ScreenCast" = "wlr";
    };
  };

  virtualisation = {
    libvirtd = {
      enable = true;
      qemu = {
        package = pkgs.qemu;
        vhostUserPackages = [pkgs.virtiofsd];
        swtpm.enable = true;
      };
    };
    waydroid.enable = true;
    docker = {
      enable = true;
    };
  };

  networking = {
    hostName = "nixos";
    networkmanager = {
      enable = true;
      dns = lib.mkForce "none";
      plugins = [
        pkgs.networkmanager-openvpn
      ];
    };
  };

  # home-manager.users.${vars.user} = {
  # home = {
  # stateVersion = "24.05";
  # };
  # programs = {
  # home-manager.enable = true;
  # };
  # };
}
