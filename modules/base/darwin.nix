{ self, ... }:
{
  flake.modules.darwin.base =
    { lib, ... }:
    {
      imports = [ self.modules.generic.base-pkgs ];

      system.stateVersion = lib.mkDefault 7;

      nix.settings.experimental-features = [
        "nix-command"
        "flakes"
      ];
    };
}
