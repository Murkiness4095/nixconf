{ inputs, ... }:
{
  flake.nixosModules.agents =
    {
      pkgs,
      lib,
      ...
    }:
    let
      mypkgs = inputs.Murkiness4095.packages.${pkgs.stdenv.hostPlatform.system};
      llm-agents = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system};
    in
    {
      environment.systemPackages =
        with pkgs;
        [
          llm-agents.antigravity-cli
          llm-agents.codex
          llm-agents.claude-code
          llm-agents.opencode
          llm-agents.omp
          llm-agents.pi
          mypkgs.dimcode
          mypkgs.kephal
          mypkgs.kephal-zui
          bun
        ]
        ++ lib.optionals pkgs.stdenv.hostPlatform.isx86_64 [
        ];
    };
}
