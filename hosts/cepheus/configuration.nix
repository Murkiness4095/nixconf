{ inputs, self, ... }:
{
  flake.nixosConfigurations.cepheus =
    inputs.nixos-cepheus.nixosConfigurations.cepheus-base.extendModules
      {
        modules = [
          self.nixosModules.node-cepheus
        ];
      };

  flake.nixosModules.node-cepheus = { config, ... }: {
    imports = [
      self.nixosModules.base
      self.nixosModules.desktop-cepheus

      self.nixosModules.preservation
      self.nixosModules.cepheus-persistence
      self.nixosModules.sops-nix

      # self.nixosModules.mihomo
    ];

    boot.loader.systemd-boot.configurationLimit = 10;

    networking.hostName = "cepheus";
    networking.networkmanager = {
      enable = true;
      wifi.powersave = false;
    };
    networking.firewall = {
      enable = false;
      allowedTCPPorts = [ ];
      allowedUDPPorts = [ ];
    };

    # --- 开启自定义模块 ---
    my.base.user.enable = true;

    # 手机上只有触摸屏，tuigreet 之类的文本登录器没法输入。直接把屏幕交给
    # Denial 的锁屏：它的 mobile shell 自带屏幕键盘，用 PAM 密码解锁后
    # 就是正常会话。greetd 只负责把会话拉起来并管理 logind 会话。
    services.greetd = {
      enable = true;
      settings = {
        initial_session = {
          command = "${config.programs.denial.package}/bin/denial-session --start-locked";
          user = config.my.base.user.name;
        };
        # 注销后再次进入锁屏，而不是回到没有键盘的文本登录界面。
        default_session = {
          command = "${config.programs.denial.package}/bin/denial-session --start-locked";
          user = config.my.base.user.name;
        };
      };
    };

    system.stateVersion = "26.11";
  };
}
