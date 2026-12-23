{ ... }:
{
  flake.nixosModules.droidloom-autostart =
    { config, lib, ... }:
    {
      options.programs.droidloom.autostart = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Whether Droidloom starts automatically with the graphical session.";
      };

      config = lib.mkIf config.programs.droidloom.enable {
        systemd.user.services.droidloom.wantedBy = lib.mkIf config.programs.droidloom.autostart [
          "graphical-session.target"
        ];
      };
    };
}
