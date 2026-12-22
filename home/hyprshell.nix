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

    #  glass on black
    style = ''
      :root {
        --border-color: rgba(255, 255, 255, 0.10);        /* hairline */
        --border-color-active: rgba(255, 255, 255, 0.55); /* focus, readable at a glance */
        --bg-color: rgba(28, 28, 28, 0.42);               /* glass */
        --bg-color-hover: rgba(36, 36, 36, 0.65);         /* glass-hover */
        --bg-window-color: rgba(24, 24, 24, 0.60);        /* glass-strong, lighter */
        --popover-bg-color: rgba(24, 24, 24, 0.60);
        --text-color: #ededed;
        --border-radius: 12px;
        --border-size: 1px;
        --border-style: solid;
        --window-padding: 0;
      }

      .window, tooltip {
        font-family: "GeistMono Nerd Font Propo", "GeistMono Nerd Font", monospace;
      }

      tooltip {
        border-width: 1px;
      }

      /* Search pill */
      .launcher-input {
        border-radius: 9999px;
        background: rgba(28, 28, 28, 0.42);
        border: 1px solid rgba(255, 255, 255, 0.10);
        padding: 6px 16px;
        font-size: 1.25rem;
      }

      .launcher-item-inner {
        font-size: 1.25rem;
      }

      /* Metadata and keyboard hints: mono, faint */
      .launcher-item-details,
      .launcher-key,
      .launcher-plugin-key {
        font-family: "GeistMono Nerd Font Propo", monospace;
        color: #6b6b6b;
      }

      .workspace {
        font-weight: 600;
        color: #a1a1a1;
      }

      /* No green glow: colour is for status only */
      .workspace.special {
        box-shadow: none;
        border-style: dashed;
      }
    '';
  };
# short sleep for hyprshell 
  # see GDK_WAYLAND_DISABLE note in hyprland.nix: lets the blur layer rules apply
  systemd.user.services.hyprshell.Service.Environment = [ "GDK_WAYLAND_DISABLE=ext_background_effect_manager_v1" ];

  systemd.user.services.hyprshell.Service.ExecStartPost =
    "-${pkgs.bash}/bin/sh -c 'sleep 3 && ${hyprctl} reload'";

  wayland.windowManager.hyprland.settings.layer_rule = map
    (namespace: { match = { inherit namespace; }; blur = true; ignore_alpha = 0; })
    [ "hyprshell_overview" "hyprshell_switch" "hyprshell_launcher" ];
}
