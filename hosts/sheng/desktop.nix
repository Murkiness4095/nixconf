{ inputs, self, ... }:
{
  flake.nixosModules.desktop-sheng =
    { pkgs, ... }:
    let
      nixpakApps = inputs.Murkiness4095.packages.${pkgs.stdenv.hostPlatform.system};
      selfpkgs = self.packages."${pkgs.stdenv.hostPlatform.system}";
    in
    {
      imports = [
        inputs.Murkiness4095.nixosModules.denial
        inputs.Murkiness4095.nixosModules.droidloom
        inputs.Murkiness4095.nixosModules.steam-aarch64

        self.nixosModules.greeter
        self.nixosModules.file-manager
        self.nixosModules.fcitx5
        self.nixosModules.hjem
        self.nixosModules.gtk
      ];

      environment.etc."niri/host.kdl".text = ''
        input {
          disable-power-key-handling
        }
      '';

      programs.niri = {
        enable = true;
        package = selfpkgs.niri;
      };
      xdg.portal.config.niri."org.freedesktop.impl.portal.FileChooser" = "gtk";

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

        # browser
        selfpkgs.brave-origin
        selfpkgs.librewolf

        # nixpak-apps
        nixpakApps.telegram
        nixpakApps.dingtalk
        nixpakApps.feishu
        nixpakApps.qq
        nixpakApps.wechat
        nixpakApps.wechat-uos
        nixpakApps.heroic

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
        selfpkgs.kazumi
        obs-studio
        celluloid # video
        imv # image
        ffmpegthumbnailer
        poppler
        libopenraw
        libgsf
        splayer-next # 开源wyy客户端

        # office
        libreoffice

        # tools
        localsend
        mangohud

        # 剪贴板
        wl-clipboard
        cliphist

        # 截图
        grim
        slurp
        satty # 截图编辑标注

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
