{ inputs, self, ... }:
{
  flake.nixosModules.flclash = {
    imports = [
      inputs.Murkiness4095.nixosModules.flclash
    ];

    programs.flclash = {
      enable = true;
      tunMode = true;
      # owner = "username"; # inferred when exactly one normal user exists
    };
  };
}
