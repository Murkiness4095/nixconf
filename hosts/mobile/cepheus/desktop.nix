{ inputs, self, ... }:
{
  flake.nixosModules.desktop-cepheus =
    { config, pkgs, ... }:
    let
      selfpkgs = self.packages."${pkgs.stdenv.hostPlatform.system}";
    in
    {
      imports = [
        inputs.nixos-cepheus.nixosModules.denial
        self.nixosModules.droidloom-autostart
        # Droidloom 的用户级 unit 需要启停 droidloomd.service，补上共用 polkit 规则。
        self.nixosModules.droidloom-polkit

        self.nixosModules.file-manager
      ];

      programs.denial.enable = true;

      # Droidloom（Android 容器）由 nixos-cepheus 的 denial 模块随 Denial 默认启用，
      # 这里显式写出开关，并选用带 Google Play / GApps 的预编译包。
      programs.droidloom = {
        enable = true;
        gapps = true;
      };

      hardware.graphics.enable = true;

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

      environment.systemPackages = with pkgs; [
        adwaita-icon-theme
        inputs.nixos-cepheus.packages.aarch64-linux.denial-mobile-apps
        kdePackages.angelfish
        selfpkgs.kitty
        noto-fonts-color-emoji
        p7zip
      ];
    };
}
