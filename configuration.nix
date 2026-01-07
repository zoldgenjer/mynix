# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).
{pkgs, ...}: {
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
    ./packages/kubernetes.nix
    ./packages/monitoring.nix
    ./packages/tracing.nix
    ./packages/languages/javascript.nix
    ./packages/languages/rust.nix
    ./packages/webserver.nix
    ./settings.nix
  ];

  # Bootloader.
  boot = {
    loader.systemd-boot.enable = true;
    loader.efi.canTouchEfiVariables = true;
    kernelPackages = pkgs.linuxPackages_6_6;
  };



  networking.nftables.enable = true;
  networking.hostName = "nixos"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = "Asia/Jakarta";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  security.rtkit.enable = true;
  security.acme = {
    acceptTerms = true;
    defaults.email = "zoldgenjer@gmail.com";
  };

  # SERVICES

  services.disnix = {
    enable = false;
  };

  services.postgresql = {
    enable = true;
    ensureDatabases = ["gitea" "nextcloud" "hydra"];
    ensureUsers = [
      {
        name = "nextcloud";
      }
      {
        name = "superuser";
      }
      {
        name = "hydra";
      }
    ];

    package = pkgs.postgresql_15;

    dataDir = "/var/lib/postgresql/15";

    settings = {
      listen_addresses = "localhost";
      port = 5432;
    };

    authentication = pkgs.lib.mkOverride 10 ''
      local all all trust
      host all all 127.0.0.1/32 trust
      host all all ::1/128 trust
    '';
  };

  services = {
    # Enable the X11 windowing system.
    # You can disable this if you're only using the Wayland session.
    xserver.enable = true;
    displayManager.defaultSession = "plasma";
    # Enable the KDE Plasma Desktop Environment.
    displayManager = {
      sddm = {
        enable = true;
        wayland = {
          enable = false;
        };
      };
    };
    desktopManager.plasma6.enable = true;

    # Configure keymap in X11
    xserver.xkb = {
      layout = "us";
      variant = "";
    };

    # Enable CUPS to print documents.
    printing.enable = false;

    # Enable sound with pipewire.
    pulseaudio.enable = false;
    pipewire = {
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

    k3s = {
      enable = false;
      role = "server";
    };

    immich = {
      enable = false;
    };

    tempo = {
      enable = false;
    };

    temporal = {
      enable = false;
    };

    apache-kafka = {
      enable = false;
    };

    # Reverse Proxy
    misskey = {
      enable = false;
    };

    homepage-dashboard = {
      enable = false;
    };

    flannel = {
      enable = false;
    };

    rke2 = {
      enable = false;
    };

    openssh = {
      enable = true;
    };

    hydra = {
      enable = false;
      hydraURL = "http://localhost:3000"; # Ganti dengan domain Anda
      notificationSender = "zoldgenjer@gmail.com";
      buildMachinesFiles = []; # Gunakan mesin lokal untuk build sementara
      useSubstitutes = true;
      extraConfig = ''
        post-build-hook = ${pkgs.writeShellScript "cachix-push" ''
          set -euo pipefail

          echo "📦 Pushing build outputs to Cachix..."

          for path in "$@"; do
            echo "→ $path"
          cachix push zoldgenjer-cache-nix "$path"
          done
        ''}
      '';
    };
    hercules-ci-agent = {
      enable = false;
    };

    cloudflared = {
      enable = false;
    };
  };

  users.users.zoldgenjer = {
    isNormalUser = true;
    description = "zoldgenjer";
    extraGroups = ["networkmanager" "wheel" "docker" "kvm" "hydra" "incus-admin"];
    packages = with pkgs; [
      kdePackages.kate
      #  thunderbird
    ];
  };

  users.users.hydra-queue-runner = {
    isSystemUser = true;
    group = "hydra-queue-runner";
  };

  users.groups.hydra-queue-runner = {};

  users.users.hydra-queue-runner.extraGroups = ["kvm"];

  # virtualisation

  virtualisation = {
    containerd = {
      enable = true;
      settings = {
        version = 2;
        plugins."io.containerd.grpc.v1.cri" = {
          sandbox_image = "registry.k8s.io/pause:3.9";
          cni.conf_dir = "/etc/cni/net.d";
          cni.bin_dir = "${pkgs.cni-plugins}/bin";
        };
      };
    };
  };
  virtualisation.incus = {
    enable = true;
  };

  # Enable touchpad support (enabled default in most desktopManager).
  # services.xserver.libinput.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.

  programs = {
    firefox.enable = true;
  };

  programs.nix-ld.enable = true;

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.interactiveShellInit = ''
    nix-new() {
      if [ $# -ne 1 ]; then
        echo "usage: nix-new <template>"
        return 1
      fi

     local template="$HOME/.templates/$1"

     if [ ! -d "$template" ]; then
       echo "❌ Template tidak ditemukan: $template"
       return 1
     fi

     if [ "$(ls -A .)" ]; then
       echo "❌ Direktori tidak kosong"
       return 1
     fi

     cp -r "$template"/* . || {
       echo "❌ Gagal menyalin template"
       return 1
     }

     echo "✅ Project dibuat dari template: $1"
     }

  '';
  environment.systemPackages = with pkgs; [
    gcc
    lua-language-server
    pyright
    gopls
    bash-language-server
    yaml-language-server
    skopeo
    
  ];

  #----=[ Fonts ]=----#
  fonts = {
    enableDefaultPackages = true;
    packages = with pkgs; [
      ubuntu-classic
      liberation_ttf
      # Persian Font
      vazir-fonts
      noto-fonts
      noto-fonts-cjk-sans
      noto-fonts-color-emoji
      liberation_ttf
      fira-code
      fira-code-symbols
      mplus-outline-fonts.githubRelease
      dina-font
      proggyfonts
      nerd-fonts.jetbrains-mono
    ];

    fontconfig = {
      defaultFonts = {
        serif = ["Liberation Serif" "Vazirmatn"];
        sansSerif = ["Ubuntu" "Vazirmatn"];
        monospace = ["Ubuntu Mono"];
      };
    };
  };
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
  system.stateVersion = "25.11"; # Did you read the comment?
}
