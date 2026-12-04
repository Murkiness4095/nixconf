{ self, inputs, ... }:
{
  flake.nixosModules.agents =
    {
      pkgs,
      lib,
      ...
    }:
    let
      mypkgs = inputs.Murkiness4095.packages.${pkgs.stdenv.hostPlatform.system};
      selfpkgs = self.packages."${pkgs.stdenv.hostPlatform.system}";
    in
    {
      environment.systemPackages =
        with pkgs;
        [
          antigravity-hub
          chatgpt
          opencode
          mypkgs.oh-my-pi
          selfpkgs.tern
          bun
        ]
        ++ lib.optionals pkgs.stdenv.hostPlatform.isx86_64 [
          mypkgs.omp-gui
          mypkgs.omp-studio
        ];
    };
}
