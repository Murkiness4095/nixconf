{ ... }:
{
  flake.modules.darwin.base =
    { lib, ... }:
    {
      system.stateVersion = lib.mkDefault 7;

      nix.settings.experimental-features = [
        "nix-command"
        "flakes"
      ];
    };
}
