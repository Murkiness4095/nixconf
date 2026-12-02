{ inputs, self, ... }:
{
  flake.nixosModules.desktop =
    { pkgs, ... }:
    let
      selfpkgs = self.packages."${pkgs.stdenv.hostPlatform.system}";
    in
    {
      imports = [
        inputs.Murkiness4095.nixosModules.denial
        inputs.Murkiness4095.nixosModules.droidloom
        inputs.umbriel.nixosModules.default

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
        # self.nixosModules.pipewire
        # self.nixosModules.power
      ];

      programs.niri = {
        enable = true;
        package = selfpkgs.niri;
      };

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

      # programs.denial.enable = true;
      # virtualisation.droidloom = {
      #   enable = true;
      #   gapps = true;
      #   user = "fall_dust";
      # };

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
