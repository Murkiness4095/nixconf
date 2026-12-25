{ self, ... }:
{
  flake.nixosModules.dae =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      patchBase = "https://raw.githubusercontent.com/nix-config/nix-config/117db3d69cda5cbb3ef8e3d90c8d07039335a870/modules/nixos/service/dae";
      doonaVersion = "0.1.0-rc.8";
      configDir = "/etc/dae";
      entry = "${configDir}/config.dae";
      dae = lib.getExe config.services.dae.package;
      prepare = pkgs.writeShellScript "prepare-dae" ''
        set -e
        ${lib.getExe' pkgs.coreutils "install"} -m 0600 ${
          config.sops.templates."dae-api.dae".path
        } ${configDir}/api.dae
        exec ${dae} validate -c ${entry}
      '';
    in
    {
      imports = [ self.nixosModules.sops-nix ];

      assertions = [
        {
          assertion = !(config.services.mihomo.enable && config.services.mihomo.tunMode);
          message = "dae and Mihomo TUN cannot be enabled on the same host.";
        }
      ];

      sops.secrets.dae-api = {
        sopsFile = ../../../secrets/dae-api.yaml;
        key = "api-secret";
      };

      sops.templates."dae-api.dae" = {
        mode = "0400";
        restartUnits = [ "dae.service" ];
        content = ''
          api {
              enabled: true
              listen: '127.0.0.1:9527'
              ui: '${configDir}/doona'
              secret: '${config.sops.placeholder.dae-api}'
              config_write: true
          }
        '';
      };

      environment.etc."dae/doona".source = pkgs.fetchzip {
        name = "doona-${doonaVersion}";
        url = "https://github.com/Zakkaus/doona/releases/download/v${doonaVersion}/doona-${doonaVersion}.tar.gz";
        hash = "sha256-7jDxCMpFbWzWhz/rD0jIigsMShnPVZel8o9qhBnFR54=";
        stripRoot = false;
      };

      systemd.tmpfiles.rules = [
        "d ${configDir} 0700 root root - -"
        "d ${configDir}/config.d 0700 root root - -"
        "C ${entry} 0600 root root - ${pkgs.writeText "config.dae" ''
          include {
              config.d/*.dae
              api.dae
          }
        ''}"
      ]
      ++
        lib.mapAttrsToList
          (
            name: text:
            "C ${configDir}/config.d/${name}.dae 0600 root root - ${pkgs.writeText "dae-${name}.dae" text}"
          )
          {
            global = "global { wan_interface: auto }\n";
            routing = "routing { fallback: direct }\n";
            subscription = "";
            node = "";
            group = "";
            dns = "";
          };

      services.dae = {
        enable = true;
        configFile = entry;
        openFirewall.enable = lib.mkDefault false;
        package = pkgs.dae.overrideAttrs (old: {
          patches = (old.patches or [ ]) ++ [
            (pkgs.fetchurl {
              url = "${patchBase}/0001-fix-embedded-base64-https-subscription.patch";
              hash = "sha256-ZR5504jLRDGqety64fKLYexQvajQMu3EJ8nUuur8GPQ=";
            })
            (pkgs.fetchurl {
              url = "${patchBase}/0002-fix-btf-extra-entries.patch";
              hash = "sha256-beLUmA7OCZlfkSC+VZRTa3qWvuw8r1rEcCGBZXS7rNY=";
            })
          ];
        });
      };

      systemd.services.dae = {
        after = [ "systemd-tmpfiles-setup.service" ];
        unitConfig.RequiresMountsFor = configDir;
        serviceConfig = {
          LoadCredential = lib.mkForce [ "" ];
          ExecStartPre = lib.mkForce [
            ""
            prepare
          ];
          ExecStart = lib.mkForce [
            ""
            "${dae} run --disable-timestamp -c ${entry}"
          ];
        };
      };
    };
}
