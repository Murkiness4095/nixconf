{
  inputs,
  self,
  ...
}:
{
  flake.nixosConfigurations.asus = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      self.nixosModules.node-asus
    ];
  };

  flake.nixosModules.node-asus =
    {
      config,
      pkgs,
      lib,
      ...
    }:
    {
      imports = [
        self.nixosModules.base
        self.nixosModules.desktop

        # hardware
        self.nixosModules.asusctl
        self.nixosModules.nvidia
        self.nixosModules.pipewire
        self.nixosModules.power
        self.nixosModules.zswap

        self.diskoConfigurations.asus
        self.nixosModules.preservation
        self.nixosModules.asus-preservation
        self.modules.nixos.sunshine
        self.nixosModules.sops-nix

        # agents
        self.nixosModules.agents

        # services
        # self.nixosModules.adguardhome
        self.nixosModules.podman
        # self.nixosModules.litellm

        # proxy
        # self.nixosModules.dae
        # self.nixosModules.flclash
        self.nixosModules.mihomo
        # self.nixosModules.sing-box
        self.nixosModules.sub-store
      ];

      nixpkgs.overlays = [
        inputs.nix-cachyos-kernel.overlays.pinned
        # splayer-next 1.1.0 的 aws-lc-sys 0.43 在 cargo-setup-hook 强制
        # AWS_LC_SYS_USE_SYSTEM=1 下找不到系统 AWS-LC；补 buildInputs 即可。
        (final: prev: {
          splayer-next = prev.splayer-next.overrideAttrs (p: {
            buildInputs = p.buildInputs ++ [ prev.aws-lc ];
          });
        })
      ];
      # boot.kernelPackages = pkgs.cachyosKernels.linuxPackages-cachyos-latest;
      boot.kernelPackages = pkgs.linuxPackages_latest;
      # boot.kernelPackages = pkgs.linuxPackages_testing;

      # Use the systemd-boot EFI boot loader.
      boot.loader.systemd-boot.enable = true;
      boot.loader.efi.canTouchEfiVariables = true;

      # do not need to keep too much generations
      boot.loader.systemd-boot.configurationLimit = 10;
      # boot.loader.grub.configurationLimit = 10;

      networking.hostName = "asus";

      networking.networkmanager = {
        enable = true;
        wifi.powersave = false;
      };

      programs.droidloom.autostart = false;

      networking.firewall = {
        enable = false;
        allowedTCPPorts = [ ];
        allowedUDPPorts = [ ];
      };

      # --- 开启自定义模块 ---
      my.base.user.enable = true;

      my.nvidia = {
        enable = true;
        open = true;
        package = config.boot.kernelPackages.nvidiaPackages.stable; # 可选
      };

      # Sub-Store 订阅管理器（模块导入后仍需显式启用，否则 mkIf 不产出任何配置）
      services.sub-store = {
        enable = true;
        port = 3002;
      };

      my.sunshine.enable = true;
      my.sunshine.autoStart = false;

      fileSystems."/mnt/data" = {
        device = "/dev/disk/by-uuid/31fcdaf7-ef08-4782-a498-bb2aeb51dc17";
        fsType = "btrfs";
        options = [
          "nofail"
          "x-gvfs-show"
        ];
      };

      # Varia 启动时若发现下载目录不存在，会把设置永久改回默认值。
      # 让它的自启单元等 /mnt/data 挂载完成后再启动。
      systemd.user.services."app-io.github.giantpinkrobots.varia@autostart" = {
        overrideStrategy = "asDropin";
        unitConfig.After = [ "mnt-data.mount" ];
      };

      fileSystems."/mnt/Games" = {
        device = "/dev/disk/by-uuid/3C900EF3900EB404";
        fsType = "ntfs";
        options = [
          "uid=1000"
          "gid=100"
          "fmask=0022"
          "dmask=0022"
          "rw"
          "exec"
          "nofail"
          "x-gvfs-show"
        ];
      };

      system.stateVersion = "25.05";
    };
}
