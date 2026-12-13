{
  inputs,
  self,
  ...
}:
{
  flake.darwinConfigurations.deMac-mini = inputs.nix-darwin.lib.darwinSystem {
    system = "aarch64-darwin";
    modules = [
      self.modules.darwin.node-deMac-mini
    ];
  };

  flake.modules.darwin.node-deMac-mini = {
    imports = [
      self.modules.darwin.base
      self.modules.darwin.sunshine
    ];

    networking.hostName = "deMac-mini";
    system.primaryUser = "fall_dust";
    my.sunshine.enable = true;
  };
}
