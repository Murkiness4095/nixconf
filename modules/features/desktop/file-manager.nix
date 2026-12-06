{ inputs, ... }:
{
  # File Manager
  flake.nixosModules.file-manager =
    { ... }:
    {
      imports = [
        inputs.luciole.nixosModules.default
      ];

      programs.luciole.enable = true;

      # 磁盘挂载
      services.gvfs.enable = true;

      # polkit agent
      security.soteria.enable = true;

    };
}
