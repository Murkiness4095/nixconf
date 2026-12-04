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

      # gparted 需要 polkit 提权执行分区操作
      security.polkit.enable = true;

      # 给文件管理器提供预览缩略图的服务
      services.tumbler.enable = true;

      # polkit agent
      security.soteria.enable = true;

      # 磁盘挂载
      services.gvfs.enable = true;
    };
}
