{ ... }:
{
  flake.nixosModules.asus-preservation =
    { user, ... }:
    {
      preservation.preserveAt."/persist" = {
        directories = [
          "/etc/asusd"
          "/etc/dae"
          "/etc/honk"
          "/etc/libvirt"
        ];

        users.${user} = {
          directories = [
            "Desktop"
            "Documents"
            "Downloads"
            "Music"
            "Pictures"
            "Public"
            "Templates"
            "Videos"

            ".local/bin"
            ".android"
            ".varia"
            ".cua-driver"
            ".minecraft"
            ".hmcl"

            # Desktop-only state
            ".kephal"
            ".vscode"
            ".var"
            "Games"
            ".renpy"
            ".steam"
            ".wine"
          ];

          files = [ ".cache/fuzzel" ];
        };
      };
    };
}
