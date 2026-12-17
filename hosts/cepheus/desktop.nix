{ inputs, self, ... }:
{
  flake.nixosModules.desktop-cepheus =
    { pkgs, ... }:
    let
      mypkgs = inputs.Murkiness4095.packages.${pkgs.stdenv.hostPlatform.system};
      selfpkgs = self.packages."${pkgs.stdenv.hostPlatform.system}";
    in
    {
      imports = [
        inputs.nixos-cepheus.nixosModules.denial

        self.nixosModules.greeter
        self.nixosModules.file-manager
        self.nixosModules.fcitx5
        self.nixosModules.hjem
        self.nixosModules.gtk
      ];

      programs.denial.enable = true;
      hardware.graphics.enable = true;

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
        selfpkgs.fuzzel

        # browser
        mypkgs.brave-origin
        mypkgs.librewolf

        # nixpak-apps
        mypkgs.telegram
        mypkgs.qq
        mypkgs.wechat

        # editor
        selfpkgs.vscode

        # terminal
        selfpkgs.alacritty
        selfpkgs.kitty

        # media
        kazumi
        celluloid # video
        imv # image
        ffmpegthumbnailer
        poppler
        libopenraw
        libgsf
        splayer-next # 开源wyy客户端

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
