# Varia 下载管理器
#
# 上游: https://github.com/giantpinkrobots/varia
# nixpkgs 中的 pkgs.varia 仍停留在 2025.10.14-1，这里按上游最新 tag 自行打包，
# 并用 wrapper 补齐托盘所需的环境。
#
# 升级: 改 version 后运行
#   nix flake prefetch github:giantpinkrobots/varia/v<version>
# 将得到的 hash 填回 src。
{
  flake.wrappers.varia =
    {
      config,
      wlib,
      pkgs,
      lib,
      ...
    }:
    let
      version = "2026.11.16";

      aria2c = "${pkgs.aria2}/bin/aria2c";
      ffmpeg = "${pkgs.ffmpeg}/bin/ffmpeg";
      sevenzip = "${pkgs._7zz}/bin/7zz";
      jsruntime = "${pkgs.quickjs}/bin/qjs";

      varia = pkgs.python3Packages.buildPythonApplication {
        pname = "varia";
        inherit version;
        pyproject = false;

        src = pkgs.fetchFromGitHub {
          owner = "giantpinkrobots";
          repo = "varia";
          tag = "v${version}";
          hash = "sha256-FmOIP6+B6eaa8Eg1Ueh/2EjxRlzQZnwYL4bipRtj+PU=";
        };

        # 上游假设 aria2 是 aria2-next 分支（支持 --state-dir），而 nixpkgs
        # 的 aria2 1.37 没有该选项。去掉它后由 aria2 在下载文件旁维护
        # .aria2 续传数据，Varia 自己的下载列表仍保存在 ~/.varia。
        postPatch = ''
          sed -i '/--state-dir=/d' src/download/aria2_instance.py

          # 下载目录暂时不可用（例如所在磁盘尚未挂载）时，Varia 会把设置
          # 永久改回默认值；打补丁后只本次会话回退，配置保留用户设置。
          patch $(find src -name variamain.py -print -quit) < ${./varia-keep-download-dir.patch}
        '';

        nativeBuildInputs = with pkgs; [
          meson
          ninja
          pkg-config
          gobject-introspection
          wrapGAppsHook4
          desktop-file-utils
          gettext
        ];

        # gtk3 与 libayatana-appindicator 供托盘子进程使用
        # （tray_linux_appindicator.py 是 GTK3 程序）。
        buildInputs = with pkgs; [
          libadwaita
          gtk3
          libayatana-appindicator
        ];

        dependencies = with pkgs.python3Packages; [
          pygobject3
          aria2p
          yt-dlp
          emoji-country-flag
          dbus-next
          requests
          libtorrent-rasterbar
        ];

        # 上游的 bin/varia 是 bash 脚本，负责猜二进制路径；这里直接绕过它，
        # 由 wrapper 通过 --add-flag 传入确定的路径。
        postInstall = ''
          rm "$out/bin/varia"
          mv "$out/bin/varia-py.py" "$out/bin/varia"
        '';

        dontWrapGApps = true;
        preFixup = ''
          makeWrapperArgs+=(
            "''${gappsWrapperArgs[@]}"
            # 托盘子进程会重新启动 Python；Nix 的 sitecustomize 会把
            # NIX_PYTHONPATH 从环境中删除，导致子进程找不到 gi。
            --prefix PYTHONPATH : "${pkgs.python3Packages.pygobject3}/${pkgs.python3.sitePackages}"
            --add-flag "${aria2c}"
            --add-flag "${ffmpeg}"
            --add-flag "${sevenzip}"
            --add-flag "quickjs"
            --add-flag "${jsruntime}"
            --add-flag "NOSNAP"
          )
        '';

        meta = {
          description = "Download manager based on aria2, libtorrent and libadwaita";
          homepage = "https://giantpinkrobots.github.io/varia";
          license = lib.licenses.mpl20;
          mainProgram = "varia";
          platforms = lib.platforms.linux;
        };
      };
    in
    {
      imports = [ wlib.modules.default ];

      config.package = varia;
    };
}
