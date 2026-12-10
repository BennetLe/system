{
  pkgs,
  inputs,
  config,
  ...
}: let
  thmVpncScript = pkgs.writeShellScript "thm-vpnc-script" ''
    ${pkgs.vpnc-scripts}/bin/vpnc-script "$@"
    rc=$?
    case "$reason" in
      connect)
        # Split DNS: *.thm.de → THM DNS via tunnel, everything else unchanged
        ${pkgs.systemd}/bin/resolvectl dns "$TUNDEV" $INTERNAL_IP4_DNS
        ${pkgs.systemd}/bin/resolvectl domain "$TUNDEV" '~thm.de'
        # Tunnel is IPv4-only → stop IPv6 from bypassing it
        ${pkgs.iproute2}/bin/ip -6 route replace unreachable default metric 1
        ;;
      disconnect)
        ${pkgs.iproute2}/bin/ip -6 route del unreachable default metric 1 2>/dev/null || true
        ;;
    esac
    exit $rc
  '';

  thmVpnRoot = pkgs.writeShellScript "thm-vpn-root" ''
    set -eu
    { read -r user; read -r pass; } < ${config.age.secrets.thm-vpn.path}
    printf '%s\n' "$pass" | exec ${pkgs.openconnect}/bin/openconnect \
      --script ${thmVpncScript} \
      -u "$user" \
      --passwd-on-stdin \
      vpn.thm.de "$@"
  '';

  thm-vpn = pkgs.writeShellScriptBin "thm-vpn" ''
    exec sudo ${thmVpnRoot} "$@"
  '';
in {
  imports = [
    ./hardware-configuration.nix
    ./hardware.nix
    ./secrets.nix
    ../../modules/homepage.nix
  ];

  home-manager = {
    extraSpecialArgs = {inherit inputs;};
    users = {
      bennet = import ../../home/bennet.nix;
    };
  };

  stylix = {
    targets = {
      spicetify.enable = false;
    };
  };

  users = {
    groups = {
      media = {};
    };
    users = {
      bennet.extraGroups = ["media"];
      sonarr.extraGroups = ["media"];
    };
  };

  programs = {
    # haguichi.enable = true;
    streamcontroller.enable = true;
    spicetify = let
      spicePkgs = inputs.spicetify-nix.legacyPackages.${pkgs.stdenv.hostPlatform.system};
    in {
      enable = true;
      theme = spicePkgs.themes.text;
      colorScheme = "CatppuccinMocha";
      enabledExtensions = [
        {
          name = "volume-ws.js";
          src = builtins.path {
            path = ./extern/spicetify;
          };
        }
      ];
    };
    kdeconnect = {
      enable = true;
      package = pkgs.kdePackages.kdeconnect-kde;
    };

    rsi-launcher = {
      enable = true;
      preCommands = ''
        export MANGOHUD=1
      '';
      # Uncomment if you get cursor problems under Hyprland/niri:
      # patchXwayland = true;
      # Fallback if wine-astral gives trouble:
      # umu.enable = true;  # GE-Proton via umu-launcher
    };
  };

  boot = {
    loader = {
      systemd-boot = {
        enable = true;
        configurationLimit = 3;
      };
      timeout = 5;
    };
    extraModprobeConfig = ''
      options cfg80211 ieee80211_regdom=DE
    '';
  };
  environment = {
    systemPackages = with pkgs;
      [
        # package overlays
        # (import ./pkgs/idea-community.nix {inherit pkgs;})
        # Game dev
        pixelorama
        blockbench

        # VM
        libvirt
        looking-glass-client
        virtio-win
        kvmtool
        libguestfs-with-appliance
        dmg2img

        # Games
        vintagestory
        protonup-ng
        atlauncher
        prismlauncher
        heroic
        (lutris.override {
          extraPkgs = pkgs: [pkgs.vulkan-tools];
        })
        r2modman
        melonds
        tome4

        # Astrophotography
        graxpert

        joplin-desktop
        vial
        rocmPackages.rocminfo
        rocmPackages.clr.icd
        tor-browser
        btop-rocm
        vivaldi
        cloudflared
        nmap
        sqlite-web
        google-chrome
        tesseract
        nettools
        spice
        virt-viewer
        element-desktop
        kid3-qt
        picard
        kdePackages.qt5compat
        libqalculate
        monero-gui
        distrobox
        tigervnc
        rmpc
        freetube
        mpv
        dive
        podman-tui
        podman-compose
        jdk
        jdk25
        # handbrake
        freerdp
        gnome-multi-writer
        cartridges
        lmstudio
        affinity-v3
        httptoolkit
        frida-tools
        objection
        tsukimi
        unsloth-desktop
        winboat
        (lib.hiPrio (pkgs.writeShellScriptBin "xfreerdp" ''
          exec ${pkgs.xwayland-run}/bin/xwayland-run -- ${pkgs.freerdp}/bin/xfreerdp "$@"
        ''))
        lmms
        rusty-path-of-building
        wordcraft
        cadcraft
        pdfcraft
        photocraft
        lightcraft
        vectorcraft
        soundcraft
        deckcraft
        iw
        thm-vpn
      ]
      ++ [
        pkgsRocm.blender
      ];
  };

  services = {
    sabnzbd = {
      enable = true;
      allowConfigWrite = true;
      settings = {
        misc.port = 12345;
      };
    };
    tuned.enable = true;
    postgresql = {
      enable = true;
      package = pkgs.postgresql_15;
      ensureDatabases = ["msf"];
      ensureUsers = [
        {
          name = "msf";
          ensureDBOwnership = true;
        }
      ];
    };
    jackett.enable = true;
    flaresolverr.enable = true;
    # logmein-hamachi.enable = true;
    i2pd = {
      enable = true;
      settings = {
        ipv4 = true;
        ipv6 = true;
        port = 30777;

        ntcp2.port = 30776;

        http.enabled = true; # web console
        httpproxy.enabled = true;
        socksproxy.enabled = true;
        i2pcontrol.enabled = true;
        i2cp.enabled = true;
        bob.enabled = true;
        sam.enabled = true;
      };
    };
    jellyfin = {
      enable = true;
      openFirewall = true;
      user = "bennet";
    };
    seerr = {
      enable = true;
      openFirewall = true;
    };
    radarr = {
      enable = true;
      group = "media";
    };
    sonarr = {
      enable = true;
      group = "media";
    };
    prowlarr = {
      enable = true;
    };
    shoko = {
      enable = true;
    };
    bazarr = {
      enable = true;
      group = "media"; # write .srt files next to sonarr/radarr-managed media
    };
    monero = {
      enable = true;
      dataDir = "/media/IronWolf/monero";
    };
    tailscale = {
      enable = true;
      openFirewall = true;
      extraSetFlags = [
        "--accept-dns=false"
      ];
    };
    mpd = {
      enable = true;
      user = "bennet";
      settings = {
        music_directory = /home/bennet/Music/music;
        audio_output = [
          {
            type = "pulse";
            name = "My PulseAudio";
          }
        ];
      };
    };
    spice-vdagentd.enable = true;
    openssh = {
      enable = true;
      ports = [22];
      settings = {
        PasswordAuthentication = true;
        AllowUsers = ["bennet"];
        UseDns = true;
        X11Forwarding = false;
        PermitRootLogin = "prohibit-password";
      };
    };
    # ollama = {
    #   enable = true;
    #   acceleration = "rocm";
    #   rocmOverrideGfx = "11.0.1";
    # };
    monado = {
      enable = true;
      defaultRuntime = true;
    };
  };
  virtualisation = {
    podman = {
      enable = true;
      defaultNetwork.settings = {
        dns_enabled = true;
      };
    };
    docker = {
      enable = true;
    };
  };
  nixpkgs = {
    overlays = [
    ];
  };
  networking = {
    nameservers = [
      "100.84.167.89"
      "192.168.178.150"
      "1.1.1.1"
    ];
    search = [
      "tailcd4427.ts.net"
    ];
    interfaces = {
      # enp12s0u2 = {
      #   ipv4.addresses = [
      #     {
      #       address = "192.168.1.1";
      #       prefixLength = 24;
      #     }
      #   ];
      # };
    };
    firewall = {
      enable = true;
      allowedTCPPorts = [3240 42420 1714 1764 1234 4567 4004 1337 8080 30777 30776];
      allowedUDPPorts = [42420 5353 1714 1764 1234 4567 4004 1337 8080 30777 51820];
      trustedInterfaces = ["tun0"];
    };
    hosts = {
      # "10.129.251.69" = ["editor.htb"];
    };
    networkmanager.wifi.powersave = false;
  };

  systemd = {
    services = {
      mpd.environment = {
        # https://gitlab.freedesktop.org/pipewire/pipewire/-/issues/609
        XDG_RUNTIME_DIR = "/run/user/1000";
      };
      monero.unitConfig = {
        RequiresMountsFor = "/media/IronWolf";
      };
    };
    user = {
      services.monado.environment = {
        STEAMVR_LH_ENABLE = "1";
        XRT_COMPOSITOR_COMPUTE = "1";
      };
    };
    tmpfiles.rules = [
      "d /media/IronWolf/downloads 2775 root media -"
    ];
  };

  security = {
    sudo = {
      extraRules = [
        {
          users = ["bennet"];
          commands = [
            {
              command = "${pkgs.linuxPackages.usbip}/bin/usbip";
              options = ["NOPASSWD"];
            }
            {
              command = "/run/current-system/sw/bin/usbip";
              options = ["NOPASSWD"];
            }
          ];
        }
      ];
    };
    pki.certificateFiles = [
      ./../../modules/certs/mitmproxy-ca-cert-bennet.pem
      ./../../modules/certs/burp.pem
      ./../../modules/certs/zap_root_ca.cer
    ];
  };

  hardware = {
    graphics = {
      enable = true;
      enable32Bit = true;
      extraPackages = [pkgs.rocmPackages.clr.icd];
    };
    printers = {
      ensurePrinters = [
        {
          name = "Canon_G4010";
          deviceUri = "ipp://192.168.178.40/ipp/print";
          model = "everywhere";
        }
      ];
      ensureDefaultPrinter = "Canon_G4010";
    };
    enableRedistributableFirmware = true;
  };

  nix.settings = {
    extra-substituters = ["https://nix-citizen.cachix.org"];
    extra-trusted-public-keys = ["nix-citizen.cachix.org-1:lPMkWc2X8XD4/7YPEEwXKKBg+SVbYTVrAaLA2wQTKCo="];
  };

  zramSwap = {
    enable = true;
    memoryPercent = 50;
  };
}
