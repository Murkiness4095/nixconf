{ inputs, ... }:
{
  flake.nixosModules.preservation =
    { user, ... }:
    {
      imports = [
        inputs.preservation.nixosModules.default
      ];

      systemd.suppressedSystemUnits = [ "systemd-machine-id-commit.service" ];

      preservation = {
        enable = true;

        preserveAt."/persist" = {
          directories = [
            "/var/log"
            "/var/lib"
            "/var/lib/bluetooth"
            "/var/lib/flatpak"
            "/var/lib/nixos"
            "/var/lib/systemd"
            "/etc/NetworkManager/system-connections"
            "/etc/asusd"
            "/etc/dae"
            "/etc/honk"
            "/etc/libvirt"
            "/etc/nixos"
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
              "Desktop"
              "Documents"
              "Downloads"
              "Music"
              "Pictures"
              "Public"
              "Templates"
              "Videos"

              ".config"
              ".local/bin"
              ".local/share"
              ".local/state"
              ".ssh"
              ".android"
              ".vscode"
              ".var"
              ".varia"

              ".agents"
              ".codex"
              ".cua-driver"
              ".kephal"
              ".omp"
              ".pi"

              "Games"
              ".renpy"
              ".minecraft"
              ".hmcl"
              ".steam"
              ".wine"
            ];

            files = [
              ".cache/fuzzel"
            ];
          };
        };
      };
    };
}
