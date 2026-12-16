{ self, ... }:
{
  flake.nixosModules.base-pkgs =
    {
      pkgs,
      user,
      ...
    }:
    let
      selfpkgs = self.packages."${pkgs.stdenv.hostPlatform.system}";
    in
    {
      imports = [ self.modules.generic.base-pkgs ];

      programs.fish = {
        enable = true;
        package = selfpkgs.fish;
      };

      programs.starship = {
        enable = true;
        package = selfpkgs.starship;
      };

      users.users.${user}.shell = selfpkgs.fish;

      programs.yazi = {
        enable = true;
        package = selfpkgs.yazi;
      };

      environment.systemPackages = with pkgs; [
        # NixOS-only
        selfpkgs.fastfetch
        selfpkgs.neovim
        vim
        atftp # 或者 tftp-hpa
        lshw
        smartmontools
        parted
        dmidecode
        nix-ld
        wlr-randr
        microfetch
      ];
    };
}
