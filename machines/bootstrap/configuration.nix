{
  config,
  lib,
  pkgs,
  ...
}:
let
  sshPubKey = "ssh-mldsa44-ed25519 AAAAE3NzaC1tbGRzYTQ0LWVkMjU1MTkAAAVAYxZ+yFrR7Jg9EmoUmOMRw7WvgU8ASy/iuz+kGJLb4Of8LwQ22kTiLnEtplN5bvXTj6LJ9QfHSjBzZMerFzuyETimE1ARRn0+LtTehhhvbMGT7BMkoecLoK1njNnHLutfTjBVd3XiUVEpF/xInzUKD4NF2h+FIBl9QEwnNnfI0KNPoyp7d2GaRUma9kkne1aKJuybMW6rCEV38U99p/FWkPQ41HIFVcAn1H4FeCyjvLhyQFuGrZcooMWqsH+8gXyrCI6AvxAQv4lzMYiSCa01IlBiDZsTHGO1QBPjrfpmDNf+Ur94PHfkVv9DXgdKNF3+KSM8Lc79IdbBY1uri3+y4h7bzXWHz3laeEAnFPEL1mShn1zvCuWCRvxzMv6FwUxIUoibTNDATbiYq9HOXOpS0lFvc3G1MEdgzDLWGhgO25GKpsC7Y/JDKUhyRsIBgNuwMTWnf0AV+Qg047Ll4OJD398EEUvDR1LtXO782HkcY7vXLeWuLLfK3zbJLqxZUSZsYSJm7DDtG/TiNjJS4FGs1GdjwesPlKbemoTEll6jCdnjS6r2TfSH2UbT6JD5oTsTpZL7VK7c6T0M1Ffazf8YnI5a4EofPeK64sSFgItxVSNiXTY8QlOMVROrk9yvU/g4CJyO5fu9edVu/GXUZuqhjyDoq17YcMbdg8jHcU6nULPQJu1bgmlcrFSWui8A5YXWesMa9TL3Ow7TjTFWapx2sZE/nygEmE4xURajx9VYk8DZMrrkETR356w3eBtOtYTExosD3Yfo5fX1bAtzbdFBNpQi8aZUXVJsJPmOeTyr2I+s8C3JRJlZnuIUEr7cdtgISueJ74d8QY+M26DIUgFZUO/HDvXWoJT0OakMeDCRM6Jz2HPiIvAdkIJ9TYZJuWmMLTLIawV3p2VL8J0jgLjBChNUEwjuXtcP8Ey997Zyv3Vf8kQyj0JQpkMCnK2XKFSvh6UGoQLKKAJHcGOc7YjiBpJRvBKKcczQiOCXl25eSFzJacn9/UqmpmKst56Re8LR3lEv6Bj7BysGjosFGooHmM/XQLt/yoVia8q2K896+mlY8CjdUm0PAwmn5dky7fOqSK8SldsnF3ax7q3doIQhPn8vSuhvkyv89UbGb7GrwM32dZrCiYxvqMW6TmZEb2arpfxGVS1C5x/Os6cBSHKagvDXHjeW9wjYeFHpHGx8XXqL5Y1+AlZ3SRFezWHcU9vp0wYPwBSP8ZOPUuxsIYc6moNBAFrNYH/bkqPUaCpXl6v2eyb+uyDIj+GlLwJGxQzuvtX6xiIJq5to93PiWwPec9q9NIy3OZOaPR6wgFFY/4kB2Dqw5Em5eSe6H0WnPyYgCC8KvEPsf1d9BJ3IYdTp5PfHnEgYHzEwBcH+0785UvZQE/TwC1OUD+Seg8pSIcnp3AV10CwExrbH1fvt5qKHAEWdqYFR+1H79IeW1wzm+KPAm6B01zxMBkTtwwrw19Yb2y2kN9GC+lyXiuVcVeHCix1galL7M6gmBhB9ZRlxVAkn/De3LYSwKcHgyPVs40sA0GJ2pxFkQjGACJXIQxcgTlTRjEANEAD/7pwvh2wnm1ftDayrswCq+gtb0ksxT+kaf/uPEpKvohNvK0mJRuDb/zp9wn0pxLu83mqgS1B5kC3RmMKOYirWCZD8EEBk6u8HA2ayv2qxqab3KkOmy8ykrtB/1321TdaTpXyCeRDuS63loHyhALvSMJn6ehH6QRy1C0fchz6oDdE/QJSTnsb/ZWjeyrYICrKUZCqDtlD4U09KuJ42dGjMs7qw+K3aBvN3 jtremesay@nemo-2026-12";
in

{
  imports = [
    ./hardware-configuration.nix
  ];
  networking.hostName = "nixoes";
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.kernelPackages = pkgs.linuxPackages_latest;
  networking.networkmanager.enable = true;
  time.timeZone = "Europe/Paris";
  i18n.defaultLocale = "en_US.UTF-8";
  console = {
    #font = "Lat2-Terminus16";
    keyMap = "fr-bepo-latin9";
    earlySetup = true;
  };

  users.groups = {
    deployrs = {
    };
  };

  users.users = {
    root = {
      openssh.authorizedKeys.keys = [
        sshPubKey
      ];
    };

    deployrs = {
      isNormalUser = true;
      group = config.users.groups.deployrs.name;
      openssh.authorizedKeys.keys = [
        sshPubKey
      ];
    };
  };

  security.sudo.extraRules = [
    {
      groups = [ config.users.groups.deployrs.name ];
      commands = [
        {
          command = "ALL";
          options = [ "NOPASSWD" ];
        }
      ];
    }
  ];

  services.openssh.enable = true;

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
  system.stateVersion = "26.11"; # Did you read the comment?
}
