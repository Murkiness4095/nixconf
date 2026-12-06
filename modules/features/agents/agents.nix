{ self, inputs, ... }:
{
  flake.nixosModules.agents =
    {
      pkgs,
      lib,
      ...
    }:
    let
      selfpkgs = inputs.Murkiness4095.packages.${pkgs.stdenv.hostPlatform.system};
    in
    {
      environment.systemPackages =
        with pkgs;
        [
          antigravity-cli
          codex
          opencode
          selfpkgs.oh-my-pi
          selfpkgs.kephal
          bun
        ]
        ++ lib.optionals pkgs.stdenv.hostPlatform.isx86_64 [
        ];
    };
}
