{
  flake.nixosModules.cepheus-persistence =
    { config, user, ... }:
    {
      cepheus.rootfs.tmpfsRoot = {
        enable = true;
        size = "25%";
        persistHome = false;
        persistSystem = false;
      };

      my.preservation.persistPath = "/sysroot-storage";

      preservation.preserveAt.${config.my.preservation.persistPath} = {
        directories = [
          {
            directory = "/root/.ssh";
            mode = "0700";
          }
        ];

        # Shared rules already cover .config, .local/share, .local/state and .ssh.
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

      services.journald.settings.Journal.SystemMaxUse = "256M";
    };
}
