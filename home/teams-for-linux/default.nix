# teams-for-linux: package, theme, link handler and autostart in one place.
# Imported per host 
{ lib, pkgs, ... }:
let
  inherit (lib.generators) mkLuaInline;
in
{
  home.packages = [ pkgs.teams-for-linux ];

  # Theme overrides Fluent UI design tokens.
  xdg.configFile."teams-for-linux/config.json".text = builtins.toJSON {
    appearance = {
      followSystemTheme = false;
      cssLocation = "${./teams-for-linux.css}";
    };
  };

  xdg.mimeApps.defaultApplications."x-scheme-handler/web+msteams" = [ "teams-for-linux.desktop" ];

  wayland.windowManager.hyprland.settings.on = [
    {
      _args = [
        "hyprland.start"
        (mkLuaInline ''
          function()
            hl.exec_cmd("teams-for-linux --force-dark-mode")
          end'')
      ];
    }
  ];
}
