pkgs:
pkgs.varia.overrideAttrs (old: {
  # The tray subprocess runs a Python script outside the wrapped Varia entry point.
  preFixup = (old.preFixup or "") + ''
    makeWrapperArgs+=(
      --prefix PYTHONPATH : "${pkgs.python3Packages.dbus-next}/${pkgs.python3.sitePackages}"
    )
  '';
})
