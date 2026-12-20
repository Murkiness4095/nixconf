{
  # Droidloom's session unit starts and stops the system-wide droidloomd.service
  # through systemctl. polkit would ask an administrator to authenticate for
  # that on every start and stop; the Arch package installs the same rule for
  # its desktop user, while the NixOS modules leave it out.
  flake.nixosModules.droidloom-polkit =
    {
      config,
      lib,
      user,
      ...
    }:
    {
      security.polkit.extraConfig = lib.mkIf (config.programs.droidloom.enable or false) ''
        polkit.addRule(function(action, subject) {
          if (action.id === "org.freedesktop.systemd1.manage-units" &&
              subject.user === ${builtins.toJSON user} &&
              action.lookup("unit") === "droidloomd.service" &&
              (action.lookup("verb") === "start" || action.lookup("verb") === "stop")) {
            return polkit.Result.YES;
          }
        });
      '';
    };
}
