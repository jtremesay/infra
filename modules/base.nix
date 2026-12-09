{ pkgs, ... }:
{
  # Configure console keymap
  console = {
    # Cannnot use "fr-bepo" :(
    # https://github.com/NixOS/nixpkgs/issues/182631
    keyMap = "fr-bepo-latin9";
    earlySetup = true;
  };

  # Configure internationalization
  i18n = {
    defaultLocale = "en_US.UTF-8";
    extraLocaleSettings = {
      LC_ADDRESS = "fr_FR.UTF-8";
      LC_IDENTIFICATION = "fr_FR.UTF-8";
      LC_MEASUREMENT = "fr_FR.UTF-8";
      LC_MONETARY = "fr_FR.UTF-8";
      LC_NAME = "fr_FR.UTF-8";
      LC_NUMERIC = "fr_FR.UTF-8";
      LC_PAPER = "fr_FR.UTF-8";
      LC_TELEPHONE = "fr_FR.UTF-8";
      LC_TIME = "fr_FR.UTF-8";
    };
  };

  # Timezone
  time.timeZone = "Europe/Paris";

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # Programs
  programs.fish.enable = true;
  programs.git.enable = true;
  programs.htop.enable = true;
  programs.neovim = {
    defaultEditor = true;
    enable = true;
  };
  programs.tmux.enable = true;

  # More programs
  environment.systemPackages = with pkgs; [
    dig
    killall
    tree
    unzip
  ];

  # Enable the OpenSSH daemon.
  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
    };

    # Override to remove ed25519 key and only use RSA and mldsa44-ed25519 keys
    hostKeys = [
      {
        bits = 4096;
        path = "/etc/ssh/ssh_host_rsa_key";
        type = "rsa";
      }
      {
        path = "/etc/ssh/ssh_host_mldsa44_ed25519_key";
        type = "mldsa44-ed25519";
      }
    ];
  };
  networking.firewall.allowedTCPPorts = [
    22 # SSH
  ];

  # Locate
  services.locate = {
    enable = true;
    interval = "hourly";
  };

  # Nix configuration
  nix = {
    optimise.automatic = true;
    gc = {
      automatic = true;
      dates = "daily";
      options = "--delete-older-than 30d";
    };

    settings = {
      auto-optimise-store = true;

      experimental-features = [
        "nix-command"
        "flakes"
      ];
    };
  };

  # Sops
  sops = {
    defaultSopsFile = ../secrets/default.yaml;
    age.keyFile = "/var/lib/sops/keys.txt";
  };
}
