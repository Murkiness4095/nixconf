{
  inputs,
  self,
  ...
}:
{
  flake.nixosConfigurations.acer = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      self.nixosModules.node-acer
    ];
  };

  flake.nixosModules.node-acer =
    { lib, pkgs, ... }:
    {
      imports = [
        self.nixosModules.base
        self.nixosModules.desktop
        self.nixosModules.pipewire

        self.diskoConfigurations.acer
        self.nixosModules.preservation
        self.modules.nixos.sunshine
        self.nixosModules.sops-nix

        # proxy
        self.nixosModules.mihomo
        # self.nixosModules.sing-box
      ];

      boot.kernelPackages = pkgs.linuxPackages_latest;

      # Use the systemd-boot EFI boot loader.
      boot.loader.systemd-boot.enable = true;
      boot.loader.efi.canTouchEfiVariables = true;
      boot.loader.systemd-boot.configurationLimit = 10;

      networking.hostName = "acer";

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
      my.sunshine.enable = true;

      swapDevices = lib.mkForce [
        {
          device = "/persist/var/lib/swapfile";
          size = 8 * 1024;
        }
      ];

      system.stateVersion = "25.05";
    };
}
