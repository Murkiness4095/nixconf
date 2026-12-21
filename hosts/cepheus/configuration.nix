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
      self.nixosModules.pipewire
      self.nixosModules.zram

      self.nixosModules.preservation
      self.nixosModules.cepheus-persistence
      self.nixosModules.sops-nix

      self.nixosModules.mihomo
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

    system.stateVersion = "26.11";
  };
}
