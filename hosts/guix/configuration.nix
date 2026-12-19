{ inputs, ... }:
let
  system = "x86_64-linux";
  pkgs = inputs.nixpkgs.legacyPackages.${system};
  mypkgs = inputs.Murkiness4095.packages.${system};
in
{
  # Guix 主机上只需要一组可安装的 nixpak 应用，不需要引导 NixOS。
  flake.packages.${system} = {
    guix-nixpak-apps = pkgs.buildEnv {
      name = "guix-nixpak-apps";
      paths = [
        mypkgs.vesktop # 内置 Vencord 的 Discord 替代客户端
        mypkgs.nheko # Desktop client for the Matrix protocol
        mypkgs.telegram
        mypkgs.dingtalk
        mypkgs.feishu
        mypkgs.qq
        mypkgs.wechat
        mypkgs.wechat-uos
      ];
      ignoreCollisions = true;
    };
  };
}
