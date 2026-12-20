{ inputs, ... }:
{
  flake.nixosModules.preservation =
    {
      config,
      lib,
      user,
      ...
    }:
    let
      cfg = config.my.preservation;
    in
    {
      imports = [
        inputs.preservation.nixosModules.default
      ];

      options.my.preservation.persistPath = lib.mkOption {
        type = lib.types.str;
        default = "/persist";
        description = "Persistent storage backing the shared preservation rules.";
      };

      config = {
        systemd.suppressedSystemUnits = [ "systemd-machine-id-commit.service" ];

        preservation = {
          enable = true;

          preserveAt.${cfg.persistPath} = {
            directories = [
              "/var/log"
              "/var/lib"
              "/etc/NetworkManager/system-connections"
              "/etc/nixos"
              "/etc/droidloom"
              "/var/cache/droidloom"
            ];

            files = [
              {
                file = "/etc/machine-id";
                inInitrd = true;
              }
              {
                file = "/etc/ssh/ssh_host_ed25519_key";
                mode = "0600";
              }
              {
                file = "/etc/ssh/ssh_host_ed25519_key.pub";
                mode = "0644";
              }
            ];

            users.${user} = {
              commonMountOptions = [ "x-gvfs-hide" ];
              directories = [
                ".config"
                ".local/share"
                ".local/state"
                {
                  directory = ".ssh";
                  mode = "0700";
                }

                ".agents"
                ".antigravity"
                ".claude"
                ".codex"
                ".dimcode"
                ".omp"
                ".opencode"
                ".pi"
              ];

              files = [ ".claude.json" ];
            };
          };
        };
      };
    };
}
