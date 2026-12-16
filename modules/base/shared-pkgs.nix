{ self, ... }:
{
  flake.modules.generic.base-pkgs =
    { pkgs, ... }:
    let
      selfpkgs = self.packages."${pkgs.stdenv.hostPlatform.system}";
    in
    {
      environment.systemPackages = with pkgs; [
        # core
        herdr
        selfpkgs.git
        curl
        wget
        just
        tree
        whois
        sops
        icu

        # CLI / dev tools
        gh
        btop
        nh
        nix-output-monitor
        nvd
        nix-tree
        nil
        nixfmt
        nixpkgs-fmt
        mcp-nixos
      ];
    };
}
