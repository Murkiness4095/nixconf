{ ... }:
{
  flake.nixosModules.sheng-persistence =
    { user, ... }:
    {
      my.preservation.persistPath = "/sysroot-storage";

      sheng.rootfs.tmpfsRoot = {
        enable = true;
        size = "25%";
        persistHome = false;
      };

      preservation.preserveAt."/sysroot-storage" = {
        directories = [
          # Preserve root's SSH client state, not the entire root home.
          {
            directory = "/root/.ssh";
            mode = "0700";
          }
          "/srv/tftp"
        ];

        users.${user} = {
          directories = [
            # Current config checkout; do not lose it with the volatile home.
            "Downloads"
            "Documents"
            "Pictures"
            {
              directory = ".local/share/keyrings";
              mode = "0700";
            }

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

      # Retain boot diagnostics without unbounded persistent journal growth.
      services.journald.settings.Journal.SystemMaxUse = "256M";
    };
}
