{ self, inputs, ... }:
{
  flake.nixosModules.agents =
    {
      pkgs,
      lib,
      ...
    }:
    let
      selfpkgs = self.packages."${pkgs.stdenv.hostPlatform.system}";
    in
    {
      environment.systemPackages =
        with pkgs;
        [
          antigravity-hub
          chatgpt
          opencode
          inputs.Murkiness4095.packages.${pkgs.stdenv.hostPlatform.system}.oh-my-pi
          selfpkgs.tern
          bun
        ]
        ++ lib.optionals pkgs.stdenv.hostPlatform.isx86_64 [
          selfpkgs.omp-gui
        ];
    };
}
