{ config, ... }:
{
  services.swaync = {
    enable = true;
    settings = {
      positionX = "right";
      positionY = "top";
      layer = "overlay";
      control-center-layer = "top";
      layer-shell = true;
      cssPriority = "application";
      control-center-margin-top = 10;
      control-center-margin-bottom = 10;
      control-center-margin-right = 10;
      notification-icon-size = 64;
      notification-body-image-height = 100;
      notification-body-image-width = 200;
      timeout = 8;
      timeout-low = 5;
      timeout-critical = 0;
      fit-to-screen = true;
      notification-window-width = 400;
      keyboard-shortcuts = true;
      image-visibility = "when-available";
      transition-time = 200;
      hide-on-clear = false;
      hide-on-action = true;
      script-fail-notify = true;
      widgets = [
        "title"
        "dnd"
        "notifications"
      ];
      widget-config = {
        title = {
          text = "Notifications";
          clear-all-button = true;
          button-text = "Clear All";
        };
        dnd = {
          text = "Do Not Disturb";
        };
      };
    };
    style = ''
      @import url("${config.services.swaync.package}/etc/xdg/swaync/style.css");

      :root {
        --cc-bg: rgba(24, 24, 24, 0.60);                /* glass-strong, like rofi */
        --noti-border-color: rgba(255, 255, 255, 0.10); /* hairline */
        --noti-bg: 28, 28, 28;                          /* glass */
        --noti-bg-alpha: 0.55;
        --noti-bg-darker: rgb(20, 20, 20);
        --noti-bg-hover: rgba(36, 36, 36, 0.65);        /* glass-hover */
        --noti-bg-focus: rgba(255, 255, 255, 0.06);
        --noti-close-bg: rgba(255, 255, 255, 0.08);
        --noti-close-bg-hover: rgba(255, 255, 255, 0.18);
        --text-color: #ededed;
        --text-color-disabled: #6b6b6b;
        --bg-selected: #ededed;
        --border-radius: 16px;                          /* card */
        --notification-shadow: 0 1px 2px rgba(0, 0, 0, 0.5),
          0 16px 40px -20px rgba(0, 0, 0, 0.9);
        --font-size-body: 14px;
        --font-size-summary: 15px;
      }

      * {
        font-family: "GeistMono Nerd Font Propo", "GeistMono Nerd Font", monospace;
      }

      /* Panel: hairline edge with a soft specular top */
      .control-center {
        border: 1px solid rgba(255, 255, 255, 0.10);
        box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.20);
      }

      .notification-row .notification-background .notification:hover {
        border-color: rgba(255, 255, 255, 0.18);
      }

      /* Text ladder: summary fg, body muted, time faint */
      .notification-content .text-box .summary {
        font-weight: 600;
        color: #ededed;
      }
      .notification-content .text-box .body {
        color: #a1a1a1;
      }
      .notification-content .text-box .time {
        color: #6b6b6b;
      }

      /* Colour means something: critical gets the danger edge */
      .notification-row .notification-background .notification.critical {
        border-color: #ff6369;
      }

      .notification-content progressbar progress {
        background: #ededed;
      }

      /* Pills */
      .widget-title > button,
      .notification-row .notification-background .notification .notification-action > button {
        border-radius: 9999px;
        border: 1px solid rgba(255, 255, 255, 0.10);
        background: rgba(28, 28, 28, 0.42);
        color: #ededed;
      }
      .widget-title > button:hover,
      .notification-row .notification-background .notification .notification-action > button:hover {
        background: rgba(36, 36, 36, 0.65);
        border-color: rgba(255, 255, 255, 0.18);
      }

      .widget-title > label {
        font-weight: 600;
      }

      /* DnD toggle: off = hairline track, on = off-white pill */
      .widget-dnd switch {
        border-radius: 9999px;
        background: rgba(255, 255, 255, 0.06);
        border: 1px solid rgba(255, 255, 255, 0.10);
      }
      .widget-dnd switch slider {
        border-radius: 9999px;
        background: #a1a1a1;
      }
      .widget-dnd switch:checked {
        background: #ededed;
        border-color: #ededed;
      }
      .widget-dnd switch:checked slider {
        background: #000000;
      }
    '';
  };

  # see GDK_WAYLAND_DISABLE note in hyprland.nix: lets the blur layer rules apply
  systemd.user.services.swaync.Service.Environment = [ "GDK_WAYLAND_DISABLE=ext_background_effect_manager_v1" ];
}
