{
  config,
  lib,
  ...
}:
let
  cfg = config.slaanesh.openwebui;
in
{
  options.slaanesh.openwebui = {
    localAddress = lib.mkOption {
      type = lib.types.str;
      description = "Local IP address for the openwebui container";
    };

    host = lib.mkOption {
      type = lib.types.str;
      description = "Hostname for the openwebui service";
      default = "ai.jtremesay.eu";
    };
  };

  config = {
    sops.secrets."openwebui" = {
      sopsFile = ../secrets/openwebui.yaml;
    };

    containers.openwebui = {
      autoStart = true;
      privateNetwork = true;
      hostAddress = "192.168.100.1";
      localAddress = cfg.localAddress;

      bindMounts = {
        openwebui = {
          hostPath = config.sops.secrets."openwebui".path;
          mountPoint = "/run/secrets/openwebui";
          isReadOnly = true;
        };
      };

      config =
        { lib, ... }:
        {
          imports = [ ../../../modules/dns/resolved.nix ];

          nixpkgs.config.allowUnfree = true;

          services.open-webui = {
            enable = true;
            environment = {
              WEBUI_URL = "https://${cfg.host}";
              ENABLE_SIGNUP = "False";
            };
            environmentFile = "/run/secrets/openwebui";
            host = "0.0.0.0";
            openFirewall = true;
          };

          networking = {
            useHostResolvConf = lib.mkForce false;
          };

          system.stateVersion = "26.11";
        };
    };

    slaanesh.caddy.reverseProxies."${cfg.host}" = "${config.containers.openwebui.localAddress}:8080";
  };
}
