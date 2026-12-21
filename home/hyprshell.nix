{ ... }:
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
  };

  wayland.windowManager.hyprland.settings.layer_rule = map
    (namespace: { match = { inherit namespace; }; blur = true; ignore_alpha = 0; })
    [ "hyprshell_overview" "hyprshell_switch" "hyprshell_launcher" ];
}
