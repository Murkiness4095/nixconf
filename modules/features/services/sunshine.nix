{ ... }:
let
  shared =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      cfg = config.my.sunshine;
    in
    {
      options.my.sunshine = {
        enable = lib.mkEnableOption "Sunshine game stream host";

        capSysAdmin = lib.mkOption {
          type = lib.types.bool;
          default = true;
          description = ''
            Give the Sunshine binary CAP_SYS_ADMIN. Required for DRM/KMS
            screen capture, which is the usual path on Wayland compositors.
          '';
        };

        settings = lib.mkOption {
          type = (pkgs.formats.keyValue { }).type;
          default = { };
          description = ''
            Entries rendered into sunshine.conf. Setting this disables
            configuration through the web UI.
          '';
          example = {
            sunshine_name = "living-room";
          };
        };

        autoStart = lib.mkOption {
          type = lib.types.bool;
          default = true;
          description = "Start Sunshine automatically with the graphical session.";
        };
      };

      config.environment.systemPackages = lib.mkIf cfg.enable [ pkgs.sunshine ];
    };
in
{
  flake.modules.generic.sunshine = shared;

  flake.modules.nixos.sunshine =
    { config, lib, ... }:
    {
      imports = [ shared ];

      config = lib.mkIf config.my.sunshine.enable {
        services.sunshine = {
          enable = true;
          autoStart = config.my.sunshine.autoStart;
          openFirewall = true;
          capSysAdmin = config.my.sunshine.capSysAdmin;
          settings = config.my.sunshine.settings;
        };
      };
    };

  flake.modules.darwin.sunshine =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      cfg = config.my.sunshine;
      configFile = (pkgs.formats.keyValue { }).generate "sunshine.conf" cfg.settings;
    in
    {
      imports = [ shared ];

      config = lib.mkIf cfg.enable {
        # macOS will ask for Screen Recording / Accessibility / Input
        # Monitoring on first launch. Grant them to the wrapped binary.
        launchd.user.agents.sunshine = {
          serviceConfig = {
            ProgramArguments = [
              "${pkgs.sunshine}/bin/sunshine"
              "${configFile}"
            ];
            RunAtLoad = cfg.autoStart;
            KeepAlive = cfg.autoStart;
            ProcessType = "Interactive";
            LimitLoadToSessionType = "Aqua";
          };
        };
      };
    };
}
