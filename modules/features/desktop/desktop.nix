{ inputs, self, ... }:
{
  flake.nixosModules.desktop =
    { config, pkgs, ... }:
    let
      selfpkgs = self.packages."${pkgs.stdenv.hostPlatform.system}";
      mypkgs = inputs.Murkiness4095.packages.${pkgs.stdenv.hostPlatform.system};
    in
    {
      imports = [
        inputs.umbriel.nixosModules.default

        # 上游的 Denial 模块；包由 nix-packages 构建并发布到 cachix。
        # inputs.Murkiness4095.nixosModules.denial
        # inputs.Murkiness4095.nixosModules.droidloom

        self.nixosModules.greeter
        self.nixosModules.file-manager

        self.nixosModules.fcitx5
        # self.nixosModules.ibus
        self.nixosModules.desktop-pkgs
        self.nixosModules.hjem
        self.nixosModules.gtk
        self.nixosModules.gaming

        self.nixosModules.i18n
        self.nixosModules.display-control
      ];

      programs.niri = {
        enable = true;
        package = selfpkgs.niri;
      };

      services.gnome.gnome-keyring.enable = false;

      # programs.denial = {
      #   enable = true;
      #   package = mypkgs.denial;
      # };

      # Android 应用运行时；GApps 是独立附加包，由 gapps 开关挂载。
      # programs.droidloom = {
      #   enable = true;
      #   gapps = true;
      #   package = mypkgs.droidloom;
      #   user = config.my.base.user.name;
      # };

      # GNOME 的 FileChooser 后端会委托给 Nautilus，而 Nautilus 51 在 niri
      # 下处理 XWayland 客户端（如 Electron 版 Codex）的父窗口时会段错误，
      # 导致文件选择器打不开。强制改用 GTK 后端，绕开 Nautilus。
      xdg.portal.config.niri."org.freedesktop.impl.portal.FileChooser" = "gtk";

      programs.umbriel = {
        enable = true;
        package = selfpkgs.umbriel;
      };

      # The session launcher starts this unit, whose upstream command bypasses the wrapper.
      systemd.user.services.umbriel.serviceConfig.ExecStart = [
        ""
        "${selfpkgs.umbriel}/bin/umbriel"
      ];

      programs.noctalia = {
        enable = true;
        package = selfpkgs.noctalia;

        systemd = {
          enable = true;
          target = "graphical-session.target";
        };

        recommendedServices.enable = true;
      };

      environment.systemPackages = with pkgs; [
        uwsm
        xwayland-satellite
        file-roller
        loupe
        papers
        adwaita-icon-theme
        gnome-themes-extra
      ];
    };
}
