# dae：基于 eBPF 的 Linux 高性能透明代理。
# 配置全部由面板（doona）管理；API token 由 sops 解密到 /run/secrets。
{ inputs, ... }:
{
  flake.nixosModules.dae = { config, ... }: {
    imports = [
      inputs.Murkiness4095.nixosModules.dae
    ];

    nixpkgs.overlays = [
      inputs.Murkiness4095.overlays.default
    ];

    sops.secrets.dae-api = {
      sopsFile = ../../../secrets/dae-api.yaml;
      key = "api-secret";
    };

    services.dae = {
      enable = true;

      doona = {
        enable = true;
        secretFile = config.sops.secrets.dae-api.path;
      };
    };
  };
}
