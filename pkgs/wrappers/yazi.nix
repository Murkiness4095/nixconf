{
  flake.wrappers.yazi =
    {
      config,
      wlib,
      pkgs,
      ...
    }:
    {
      imports = [ wlib.wrapperModules.yazi ];

      config.package = pkgs.yazi;

      # Preview / search helpers yazi shells out to at runtime.
      config.runtimePkgs = with pkgs; [
        file
        fd
        ripgrep
        fzf
        imagemagick
        ffmpegthumbnailer
        poppler-utils
        ffmpeg
      ];
    };
}
