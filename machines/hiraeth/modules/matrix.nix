{
  config,
  lib,
  ...
}:
let
  cfg = config.slaanesh.matrix;
in
{
  options.slaanesh.matrix = {
    localAddress = lib.mkOption {
      type = lib.types.str;
      description = "Local IP address for the matrix container";
    };

    host = lib.mkOption {
      type = lib.types.str;
      description = "Hostname for the matrix service";
      default = "matrix.jtremesay.eu";
    };
  };

  config = {
    containers.matrix = {
      autoStart = true;
      privateNetwork = true;
      hostAddress = "192.168.100.1";
      localAddress = cfg.localAddress;

      config =
        { lib, ... }:
        {
          imports = [ ../../../modules/dns/resolved.nix ];

          services.matrix-continuwuity = {
            enable = true;
            settings = {
              global = {
                address = [ "0.0.0.0" ];
                server_name = cfg.host;
              };
            };
          };

          networking = {
            useHostResolvConf = lib.mkForce false;
            firewall.allowedTCPPorts = [
              6167
            ];
          };

          system.stateVersion = "26.11";
        };
    };

    networking = {
      firewall.allowedTCPPorts = [ 8448 ];
      nat.forwardPorts = [
        {
          sourcePort = 8448;
          proto = "tcp";
          destination = "${config.containers.caddy.localAddress}:8448";
        }
        {
          sourcePort = 8448;
          proto = "tcp";
          destination = "[${config.containers.caddy.localAddress6}]:8448";
        }
      ];
    };
    containers.caddy.config.networking.firewall.allowedTCPPorts = [ 8448 ];

    slaanesh.caddy.reverseProxies."${cfg.host}" = "${config.containers.matrix.localAddress}:6167";
    slaanesh.caddy.reverseProxies."${cfg.host}:8448" = "${config.containers.matrix.localAddress}:6167";
  };
}
