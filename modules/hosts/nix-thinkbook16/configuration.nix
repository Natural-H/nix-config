{
  self,
  inputs,
  ...
}: {
  flake.nixosModules.nixThinkbookConfig = {
    pkgs,
    config,
    ...
  }: {
    imports = [
      self.nixosModules.nixThinkbookHardware
      self.nixosModules.naturalh
    ];

    boot.loader = {
      efi = {
        efiSysMountPoint = "/boot/efi";
        # canTouchEfiVariables = true;
      };
      limine = {
        enable = true;
        efiInstallAsRemovable = true;
        package = pkgs.limine-full;
        efiSupport = true;
        maxGenerations = 50;
        secureBoot = {
          enable = true;
          autoEnrollKeys.enable = true;
          autoGenerateKeys = true;
        };
        extraEntries = ''
          /Windows
            protocol: efi
            path: uuid(9eca7320-8b60-4a37-82fd-b910d99a3d25):/EFI/Microsoft/Boot/bootmgfw.efi
        '';
        style = {
          wallpapers = [pkgs.nixos-artwork.wallpapers.catppuccin-macchiato.gnomeFilePath];

          # Catppuccin-Macchiato theme
          graphicalTerminal = {
            palette = "24273a;ed8796;a6da95;eed49f;8aadf4;f5bde6;8bd5ca;cad3f5";
            brightPalette = "5b6078;ed8796;a6da95;eed49f;8aadf4;f5bde6;8bd5ca;cad3f5";
            background = "24273a";
            foreground = "cad3f5";
            brightBackground = "5b6078";
            brightForeground = "cad3f5";
          };
        };
      };
    };

    boot.zswap.enable = true;

    fileSystems = {
      "/".options = ["compress=zstd"];
      "/home".options = ["compress=zstd"];
      "/nix".options = ["compress=zstd" "noatime"];
      "/.swap".options = ["noatime"];
    };

    swapDevices = [{device = "/.swap/swapfile";}];

    boot.kernelPackages = pkgs.linuxPackages_zen;
    hardware.enableAllFirmware = true;

    networking.networkmanager = {
      enable = true;
      dns = "systemd-resolved";
      # for some reason network manager wants to handle these
      unmanaged = ["interface-name:docker0" "interface-name:br-*"];
    };
    time.timeZone = "America/Mexico_City";

    desktop-environments.kde.enable = true;

    nix.settings.experimental-features = [
      "nix-command"
      "flakes"
    ];

    environment.systemPackages = with pkgs; [
      vim
      wget
      os-prober
      openssh
      home-manager
      p7zip
      unrar
      geoclue2
      net-tools
      sbctl

      wayland-utils
      wl-clipboard
    ];

    nix-linker.includeGuiLibraries = false;

    virtualisation = {
      docker = {
        enable = true;
        enableOnBoot = true;
      };

      libvirtd = {
        enable = true;
      };

      spiceUSBRedirection.enable = true;

      virtualbox.host = {
        enable = true;
        enableExtensionPack = true;
        # enableKvm = true; # won't let use Bridged config
      };
    };

    programs.virt-manager.enable = true;
    programs.ghidra.enable = true;

    programs.dconf.enable = true;

    programs.firefox.enable = true;
    programs.zsh.enable = true;

    programs.gamemode.enable = true;

    programs.steam = {
      enable = true;
      remotePlay.openFirewall = true; # Open ports in the firewall for Steam Remote Play
      dedicatedServer.openFirewall = true; # Open ports in the firewall for Source Dedicated Server
      localNetworkGameTransfers.openFirewall = true; # Open ports in the firewall for Steam Local Network Game Transfers
    };

    services = {
      openssh = {
        enable = true;
        settings.PermitRootLogin = "no";
      };

      sunshine = {
        enable = true;
        capSysAdmin = true;
        autoStart = false;
        openFirewall = true;
        settings = {
          openFirewall = true;
        };
      };

      cloudflare-warp = {
        enable = true;
        openFirewall = true;
      };

      sshguard = {
        enable = true;
        blacklist_threshold = 120;
      };

      resolved = {
        enable = true;
        settings = {
          Resolve = {
            DNSOverTLS = "opportunistic";
            Domains = ["~."];
          };
        };
      };

      tailscale = {
        enable = true;
        useRoutingFeatures = "client";
      };

      pipewire = {
        enable = true;
        pulse.enable = true;
      };

      printing = {
        enable = true;
        drivers = with pkgs; [hplip];
        cups-pdf = {
          enable = true;
          instances = {
            pdf = {
              settings = {
                Out = "\${HOME}/cups-pdf";
                UserUMask = "0033";
              };
            };
          };
        };
      };

      avahi = {
        enable = true;
        nssmdns4 = true;
        nssmdns6 = true;
        openFirewall = true;
      };

      geoclue2 = {
        enable = true;
      };

      joycond = {
        enable = true;
      };

      # I don't use it that much, but it's good to test stuff
      flatpak.enable = true;
    };

    location.provider = "geoclue2";

    hardware.bluetooth.enable = true; # Enable Bluetooth support
    hardware.xpadneo.enable = true;

    # nixpkgs.config.packageOverrides = pkgs: {
    #   intel-vaapi-driver = pkgs.intel-vaapi-driver.override { enableHybridCodec = true; };
    # };
    hardware.graphics = {
      # hardware.graphics since NixOS 24.11
      enable = true;
      extraPackages = with pkgs; [
        rocmPackages.clr.icd
      ];
      # extraPackages = with pkgs; [
      #   intel-media-driver # LIBVA_DRIVER_NAME=iHD
      #   intel-vaapi-driver # LIBVA_DRIVER_NAME=i965 (older but works better for Firefox/Chromium)
      #   libvdpau-va-gl
      # ];
    };

    sops.secrets = {
      "forgejo/naturalh/token-thinkbook" = {};
      "forgejo/org/token-thinkbook" = {};
    };

    services.forgejo-runner = {
      instances = {
        default = {
          enable = false;
          secrets = {
            server.connections = {
              default = {
                token_url = config.sops.secrets."forgejo/naturalh/token-thinkbook".path;
              };

              org = {
                token_url = config.sops.secrets."forgejo/org/token-thinkbook".path;
              };
            };
          };

          settings = {
            server = {
              connections = {
                default = {
                  url = "https://git.naturalh.dev";
                  uuid = "747fbccc-bf5b-49bb-b650-89835694f1e4";
                };

                org = {
                  url = "https://git.naturalh.dev";
                  uuid = "9cbbef6f-572f-4cce-817f-467cd77bd58b";
                };
              };
            };

            runner = {
              labels = [
                "ubuntu-latest:docker://ghcr.io/catthehacker/ubuntu:act-24.04"
              ];

              capacity = 16;
            };

            container = {
              network = "bridge";
              docker_host = "automount";
            };
          };
        };
      };
    };

    # environment.sessionVariables = {
    #   LIBVA_DRIVER_NAME = "iHD";
    # }; # Force intel-media-driver

    # Enable support for webcam
    # I need this even if I don't have Raptor Lake+ cpu
    # hardware.ipu6.enable = true;hello world

    # hardware.ipu6.platform = "ipu6ep";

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
    # system.stateVersion = "25.05"; # Did you read the comment?
  };
}
