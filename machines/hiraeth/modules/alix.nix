{
  config,
  lib,
  ...
}:
{
  options.slaanesh.alix = {
    localAddress = lib.mkOption {
      type = lib.types.str;
    };
    localAddress6 = lib.mkOption {
      type = lib.types.str;
    };

    sshPort = lib.mkOption {
      type = lib.types.port;
    };
  };

  config = {
    sops.secrets."alix" = {
      sopsFile = ../secrets/alix.yaml;
    };

    containers.alix = {
      autoStart = true;
      privateNetwork = true;
      hostAddress = "192.168.100.1";
      hostAddress6 = "fd00:100::1";
      localAddress = config.slaanesh.alix.localAddress;
      localAddress6 = config.slaanesh.alix.localAddress6;

      additionalCapabilities = [ "CAP_BPF" ];

      bindMounts = {
        secrets = {
          hostPath = config.sops.secrets."alix".path;
          mountPoint = "/run/secrets/alix";
          isReadOnly = true;
        };
      };

      config = { lib, pkgs, ... }: {
        imports = [ ../../../modules/dns/resolved.nix ];

        services = {
          postgresql = {
            enable = true;
            package = pkgs.postgresql_19;
            ensureDatabases = [ "camille" ];
            ensureUsers = [
              {
                name = "camille";
                ensureDBOwnership = true;
              }
            ];
          };

          openssh.enable = true;
        };

        users = {
          users.ci = {
            isSystemUser = true;
            group = "ci";
            shell = pkgs.bash;
            openssh.authorizedKeys.keys = [
              "ssh-mldsa44-ed25519 AAAAE3NzaC1tbGRzYTQ0LWVkMjU1MTkAAAVAftWAO6R0OXPRuLbG9GLG8MrCUm8I5EJMJLpe3eQV9I2bqrUTszvFHgkvLlQfhNQ2c0e06QH5NU8P7Ycd8Uf6pOmNDmxmYvyk9EpRByaQcXauFR+a6scnijIgN96fhs5RICzIJOn04d6rH7uMzQ4fynRuPJskmUjn3vROMfU9mFWCYhbIzrFFoVRKaH/BL44fjrFtwTJS5Ya7VhMtRF/reDxF2W/hAgPkDHt3P5v9dkhiFUdOJiHvpRGsqm23KsaGER+HVmkXr8AZHpx7bucKUms5J5S0GufpdRHEB4miWXDmUsIp+v5+4Rw6UErAAFcB449XYEfN0/SUoQTYchnfOq2BvlkDkyr5yDIWyD8N2PtKYVin6rUCZEIRCsp9vPX+YFfT48+jUOr+3hbMwuUfLEXwT8LSyzJo8YNPKR5rm/Yabe0+qdXFdmGZhxKJ1MmSquzz4Qs7Tfib4TAwnswk1OTjDghCoQEUNxbI/MPkmYH/9rJjNxJ3Giu/MIS69zzsmGiHgIIBk6yaFVIIOb/FO92sq+/g92vVMSFrE3qep+yaY/tBjD4O914vTMaL/EkAnD50G6ABdR93Z69R8uEDYZi1JfoRaIxC8V/TybGQ0iiYC+uJFpWuusnrpJyyw6FWzZ+dBNso+8QjOQJGkop1SaovBZK/So7fcSR+m3u33yC0m9Hqjqr6+95ao7i8OvlDdrw83EwwzuSbPu2wi4qnMeqsDuHB8nxu0LHtyccnpqk0YG7s7DYSsmDdV/0sjIPJOUY4mOeZl+lEyyvGAK0vSMymKJqnqirrzDQ5kDDCshleiU0MLUYOUd3FHSpRLbuLp26KlQKNlps6ED+IsnYKDTD8daQTNnurZOeA7E9II6eldmOYbCTZj6DAvd5VsXS1UesgRIeTuNyEQON914GBV9EXEO0Nw21oIjRt6UpXu3TgszGewiruVn2xJ+38lAimPxnLi9VuhIYRdlTawgEOihI3P2NUA6fGCfqDZbD3p+9agcZGuVIU/nV1otr4p7VgTOfwT2iXeqsTEmX0Au9tjKqEh7XWRY/yRFv7Wi/OTt/Pp2ID73of4s7YH5szeR5RLu5acdHNUdAqU+FjOAWxrdwEtogwJ8ESYHjQbKl5qgEydAvOT2ASSemuLi484Dng0N30HuWhxB4pzl43Y2syUb2NEp0xjU5WfY5guVDtPTlHBBXXF4NpjKbE/9HU+V7izgaV274J3uRwJi/uN6iOSnrPse4BTJhJIbbl/kWmGSbv5Ecpae2NKxnuA305D4fDAgkuXGRQx45+i058fuAWQUc1FzVCGeS67gSPztgSTONoS9evjWXElcdc+tzOy49Hxu4D76hIhjhSx9AozTOZalEeXRsUhWLoMlVcBtinZins158KqgdDiOpqTRDAQGyPr7nfD6kt/Z3nZItbXv7HtnMiawnlR0/2TmPSlA6RQu4HhHecWj7NQafAbZ4Cw6NrVSCMrHF+o8KXcvDDeMOC6Q36iQh+0mIlzMaCipFb09E+Hb7TKKgcbU3rPfVwyoyhstnuflwkqWrERWQOAEVAGZPRWBrVOOWFQ+4K+mXZJm2QXT6VYyXovU6Ps7VF0b9NSoGiY5oIYJt+L18Hvd7HqNBHvST5p6p5THNNL/kOMK9yNYN82Rwcjc3kmKqFqnouecl5bNk86DauoBBm5v8VsUMvgV5hvi8gPYHYGcO2HW2ZexIImacWZNpleowoNhELpXV3vkp2ErWBx62blsxoGqxMGQs286wbCrduNyC39udFbl6Zoj3ohJSLv3PatWGE alix@ci-github"
            ];
          };
          groups.ci = { };
        };

        security.sudo.extraRules = [
          {
            users = [ "ci" ];
            commands = [
              {
                command = "/run/current-system/sw/bin/systemctl restart podman-camille-web.service podman-camille-mattermost.service";
                options = [ "NOPASSWD" ];
              }
            ];
          }
        ];

        systemd.services.camille-postgresql-credentials = {
          description = "Generate and apply camille PostgreSQL credentials";
          requires = [ "postgresql-setup.service" ];
          after = [ "postgresql-setup.service" ];
          serviceConfig = {
            Type = "oneshot";
            User = "postgres";
            Group = "postgres";
            StateDirectory = "camille-db";
            StateDirectoryMode = "0700";
            UMask = "0077";
          };
          script = ''
            passwordFile=/var/lib/camille-db/password
            environmentFile=/var/lib/camille-db/oci.env

            if [ ! -s "$passwordFile" ]; then
              ${pkgs.openssl}/bin/openssl rand -hex 32 > "$passwordFile"
              chmod 0600 "$passwordFile"
            fi

            password="$(< "$passwordFile")"
            printf '%s\n%s\n' "$password" "$password" |
              ${pkgs.postgresql_19}/bin/psql -X -v ON_ERROR_STOP=1 \
                -d postgres --command='\password camille'

            printf 'DATABASE_URL=postgresql://camille:%s@localhost:5432/camille\n' \
              "$password" > "$environmentFile"
            chmod 0600 "$environmentFile"
          '';
        };

        systemd.services.podman-camille-web = {
          requires = [ "camille-postgresql-credentials.service" ];
          after = [ "camille-postgresql-credentials.service" ];
        };

        virtualisation = {
          oci-containers.containers = {
            "camille-web" = {
              pull = "newer";
              image = "docker.io/killruana/camille:v6";
              extraOptions = [ "--network=host" ];
              environment = {
                MATTERMOST_BASE_URL = "https://mattermost.jtremesay.eu";
                ALLOWED_HOSTS = "alix.jtremesay.eu";
              };
              environmentFiles = [
                "/run/secrets/alix"
                "/var/lib/camille-db/oci.env"
              ];
            };

            "camille-mattermost" = {
              pull = "newer";
              image = "docker.io/killruana/camille:v6";
              cmd = [
                "camille"
                "mattermost"
              ];
              extraOptions = [ "--network=host" ];
              environment = {
                MATTERMOST_BASE_URL = "https://mattermost.jtremesay.eu";
                ALLOWED_HOSTS = "alix.jtremesay.eu";
              };
              environmentFiles = [
                "/run/secrets/alix"
                "/var/lib/camille-db/oci.env"
              ];
            };
          };
        };

        networking = {
          useHostResolvConf = lib.mkForce false;
          firewall.allowedTCPPorts = [ 8000 ];
        };

        system.stateVersion = "26.11";
      };
    };

    slaanesh.caddy.reverseProxies."alix.jtremesay.eu" = "${config.containers.alix.localAddress}:8000";

    networking = {
      firewall.allowedTCPPorts = [ config.slaanesh.alix.sshPort ];

      nat.forwardPorts = [
        {
          sourcePort = config.slaanesh.alix.sshPort;
          proto = "tcp";
          destination = "${config.containers.alix.localAddress}:22";
        }
        {
          sourcePort = config.slaanesh.alix.sshPort;
          proto = "tcp";
          destination = "[${config.containers.alix.localAddress6}]:22";
        }
      ];
    };
  };
}
