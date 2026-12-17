{ inputs, self, ... }:
{
  flake.nixosConfigurations.cepheus =
    inputs.nixos-cepheus.nixosConfigurations.cepheus-base.extendModules
      {
        modules = [
          self.nixosModules.node-cepheus
        ];
      };

  flake.nixosModules.node-cepheus = { lib, ... }: {
    imports = [
      self.nixosModules.base
      self.nixosModules.preservation
      self.nixosModules.cepheus-persistence
      self.nixosModules.desktop-cepheus

      self.nixosModules.sops-nix

      # self.nixosModules.mihomo
    ];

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

    console.keyMap = lib.mkForce "us";
    services.openssh = {
      enable = true;
      settings.PermitRootLogin = lib.mkForce "no";
      hostKeys = lib.mkForce [
        {
          path = "/etc/ssh/ssh_host_ed25519_key";
          type = "ed25519";
        }
      ];
    };
    security.sudo.wheelNeedsPassword = lib.mkForce true;
    system.stateVersion = "26.11";
  };
}
