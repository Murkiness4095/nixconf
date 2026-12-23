{ ... }:
{
  flake.nixosModules.cepheus-persistence =
    { user, ... }:
    {
      my.preservation.persistPath = "/sysroot-storage";

      cepheus.rootfs.tmpfsRoot = {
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
        ];

        users.${user} = {
          directories = [
            "Downloads"
            "Documents"
            "Pictures"
            "Music"
            "Videos"
            "DCIM"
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
