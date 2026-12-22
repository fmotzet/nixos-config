{ lib, pkgs, osConfig, ... }:
let
  hyprctl = lib.getExe' osConfig.programs.hyprland.package "hyprctl";
in
{
  services.hyprshell = {
    enable = true;
    settings = {
      version = 4;
      windows = {
        scale = 8.5;
        items_per_row = 5;
        overview = {
          key = "super_l";
          modifier = "super";
          launcher = {
            default_terminal = "kitty";
            max_items = 6;
            plugins = {
              applications = { };
              calc = { };
              terminal = { };
              path = { };
              websearch.engines = [
                { url = "https://www.google.com/search?q={}"; name = "Google"; key = "g"; }
                { url = "https://en.wikipedia.org/wiki/Special:Search?search={}"; name = "Wikipedia"; key = "w"; }
              ];
              actions.actions = [ "lock_screen" "logout" "reboot" "shutdown" "suspend" ];
            };
          };
        };
        switch = {
          modifier = "alt";
          key = "Tab";
          filter_by = [ "current_monitor" ];
        };
      };
    };

    style = ''
      :root {
        --border-color: rgba(255, 255, 255, 0.3);
        --border-color-active: rgba(255, 255, 255, 0.9);
        --bg-color: rgba(255, 255, 255, 0.12);
        --bg-color-hover: rgba(255, 255, 255, 0.25);
        --bg-window-color: rgba(255, 255, 255, 0.12);
        --text-color: rgba(255, 255, 255, 1.0);
        --border-radius: 20px;
        --border-size: 2px;
        --border-style: solid;
        --window-padding: 0;
      }

      .launcher-input {
        border-radius: 15px;
        background: rgba(255, 255, 255, 0.22);
      }

      .launcher-item {
        border-radius: 12px;
      }

      .launcher-item:hover {
        background: rgba(255, 255, 255, 0.35);
      }
    '';
  };
# short sleep for hyprshell 
  systemd.user.services.hyprshell.Service.ExecStartPost =
    "-${pkgs.bash}/bin/sh -c 'sleep 3 && ${hyprctl} reload'";

  wayland.windowManager.hyprland.settings.layer_rule = map
    (namespace: { match = { inherit namespace; }; blur = true; ignore_alpha = 0; })
    [ "hyprshell_overview" "hyprshell_switch" "hyprshell_launcher" ];
}
