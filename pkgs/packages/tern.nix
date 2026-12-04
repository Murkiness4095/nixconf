{
  lib,
  inputs,
  ...
}:
{
  perSystem =
    { system, ... }:
    let
      pkgs = import inputs.nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };

      pname = "tern";
      version = "0.9.32";
      buildId = "20261123-074802-0dd129e";

      assets = {
        x86_64-linux = {
          suffix = "linux-x86_64.tar.gz";
          hash = "sha256-qMq86ra+NbQB5pdn9RYB5/hC6vAB/OZVozR3E/jFH3Q=";
        };

        aarch64-linux = {
          suffix = "linux-arm64.tar.gz";
          hash = "6fed2ecbb6fd57b87906da1392d7da1d1722aafff58bf616a4b98206182028b0";
        };

        aarch64-darwin = {
          suffix = "macos-arm64.dmg";
          hash = "1317f7eba454a098c79a67352ab35466e53e421f24bbe30679af0c4a91b1d366";
        };
      };

      supported = builtins.hasAttr system assets;
    in
    lib.mkIf supported {
      packages.tern =
        let
          inherit (assets.${system}) suffix hash;
          inherit (pkgs.stdenv.hostPlatform) isLinux isDarwin;
        in
        pkgs.stdenv.mkDerivation {
          inherit pname version;

          src = pkgs.fetchurl {
            url = "https://build.stencil.so/d/tern/${buildId}/Tern-${version}-${suffix}";
            inherit hash;
          };

          nativeBuildInputs = [
            pkgs.makeWrapper
          ]
          ++ lib.optionals isLinux [
            pkgs.autoPatchelfHook
          ]
          ++ lib.optionals isDarwin [
            pkgs.undmg
          ];

          buildInputs = lib.optionals isLinux [
            pkgs.stdenv.cc.cc.lib
            pkgs.libxcb
            pkgs.libxkbcommon
            pkgs.mesa
            pkgs.vulkan-loader
            pkgs.glib
          ];

          sourceRoot = lib.optionalString isDarwin ".";

          dontBuild = true;
          dontFixup = isDarwin;

          installPhase = ''
            runHook preInstall

            ${lib.optionalString isLinux ''
              install -Dm755 tern "$out/bin/tern"
            ''}

            ${lib.optionalString isDarwin ''
              mkdir -p "$out/Applications" "$out/bin"
              cp -R ./*.app "$out/Applications/"

              makeWrapper \
                "$out/Applications/Tern.app/Contents/MacOS/tern" \
                "$out/bin/tern"
            ''}

            runHook postInstall
          '';

          postFixup = lib.optionalString isLinux ''
            wrapProgram "$out/bin/tern" \
              --prefix LD_LIBRARY_PATH : ${
                lib.makeLibraryPath [
                  pkgs.libxcb
                  pkgs.libxkbcommon
                  pkgs.mesa
                  pkgs.vulkan-loader
                ]
              } \
              --prefix PATH : ${lib.makeBinPath [ pkgs.glib ]}
          '';

          meta = {
            description = "Tern — terminal and agent workspace";
            homepage = "https://tern.build";
            license = lib.licenses.unfree;
            mainProgram = pname;
            platforms = builtins.attrNames assets;
          };
        };
    };
}
