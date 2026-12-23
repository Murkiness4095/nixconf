{ inputs, self, ... }:
{
  flake.nixosModules.desktop-sheng =
    { pkgs, ... }:
    let
      mypkgs = inputs.Murkiness4095.packages.${pkgs.stdenv.hostPlatform.system};
      selfpkgs = self.packages."${pkgs.stdenv.hostPlatform.system}";
    in
    {
      imports = [
        inputs.umbriel.nixosModules.default
        inputs.Murkiness4095.nixosModules.steam-aarch64
        inputs.nixos-sheng.nixosModules.denial
        inputs.nixos-sheng.nixosModules.droidloom
        # Droidloom 的用户级 unit 需要启停 droidloomd.service，补上共用 polkit 规则。
        self.nixosModules.droidloom-polkit

        self.nixosModules.greeter
        self.nixosModules.file-manager
        self.nixosModules.fcitx5
        self.nixosModules.gtk
      ];

      nixpkgs.overlays = [
        inputs.Murkiness4095.overlays.default
      ];

      environment.etc."niri/host.kdl".text = ''
        input {
          disable-power-key-handling
        }

        // Sheng 内屏使用原生分辨率和 120 Hz。
        output "DSI-1" {
          mode "3048x2032@120"
        }
      '';

      programs.niri = {
        enable = true;
        package = selfpkgs.niri;
      };
      xdg.portal.config.niri."org.freedesktop.impl.portal.FileChooser" = "gtk";

      programs.umbriel = {
        enable = true;
        package = selfpkgs.umbriel;
      };

      environment.etc."umbriel/host.toml".text = ''
        # Sheng 内屏使用原生分辨率和 120 Hz。
        [output.DSI-1]
        mode = "3048x2032@120"
        scale = 2.25
      '';

      # The session launcher starts this unit, whose upstream command bypasses the wrapper.
      systemd.user.services.umbriel.serviceConfig.ExecStart = [
        ""
        "${selfpkgs.umbriel}/bin/umbriel"
      ];

      # Denial is the default session; its mobile shell is selected by the
      # nixos-sheng module (DENIAL_SHELL_PROFILE=mobile).
      programs.denial.enable = true;

      # Android apps in Wayland windows. Google apps (Play Store, Play
      # services and GSF) must be present before Android first starts.
      programs.droidloom = {
        enable = true;
        gapps = true;
      };

      programs.noctalia = {
        enable = true;
        package = selfpkgs.noctalia;

        systemd = {
          enable = true;
          target = "graphical-session.target";
        };

        recommendedServices.enable = true;
      };

      programs.steam-aarch64.enable = true;

      environment.systemPackages = with pkgs; [
        uwsm
        xwayland-satellite
        file-roller
        loupe
        papers
        adwaita-icon-theme
        gnome-themes-extra
        selfpkgs.fuzzel
        inputs.nixos-sheng.packages.aarch64-linux.denial-apps

        # browser
        mypkgs.brave-origin
        mypkgs.librewolf

        # nixpak-apps
        mypkgs.telegram
        mypkgs.dingtalk
        mypkgs.feishu
        mypkgs.qq
        mypkgs.wechat
        mypkgs.wechat-uos
        mypkgs.heroic

        # gaming
        mangohud
        # proton/wine
        protonplus
        winetricks

        # editor
        selfpkgs.vscode
        selfpkgs.zed

        # terminal
        selfpkgs.alacritty
        selfpkgs.kitty

        # media
        kazumi
        obs-studio
        celluloid # video
        imv # image
        ffmpegthumbnailer
        poppler
        libopenraw
        libgsf
        splayer-next # 开源wyy客户端

        # office
        mypkgs.libreoffice

        # tools
        localsend
        mangohud

        # 剪贴板
        wl-clipboard
        cliphist

        # 截图
        grim
        slurp
        mypkgs.shotori

        file-roller # 解压工具

        nwg-look # 设置gtk主题

        # system-pkgs
        mesa-demos
        gamescope
        gparted

        openh264
        gst_all_1.gst-libav
        gst_all_1.gst-plugins-bad
        gst_all_1.gst-plugins-ugly

        brightnessctl
        power-profiles-daemon

        xdg-desktop-portal
        xdg-desktop-portal-wlr

        # 解包
        libarchive
        squashfsTools

        # archives
        zip
        xz
        zstd
        unrar
        unzipNLS
        p7zip
      ];
    };
}
