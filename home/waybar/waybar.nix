{ ... }:
let
  toggle-bluetooth = builtins.toFile "toggle-bluetooth.sh" ''
    #!/usr/bin/env bash
    if bluetoothctl show | grep -q "Powered: yes"; then
        bluetoothctl power off
    else
        bluetoothctl power on
    fi
  '';
in
{
  xdg.configFile."waybar/images/nixos-baw.png".source = ./nixos-baw.png;

  programs.waybar = {
    enable = true;
    settings = {
      mainBar = {
        layer = "top";
        position = "top";
        mod = "dock";
        exclusive = true;
        passthrough = false;
        gtk-layer-shell = true;
        modules-left = [
          "group/logo-user"
          "group/hardware"
        ];
        modules-center = [
          # "hyprland/window"
          "clock"
          "hyprland/workspaces"
        ];
        modules-right = [
          # "cava"
          "tray"
          # "keyboard-state"
          # "bluetooth"
          "battery"
          "group/backlight-and-slider"
          "group/audio-output-and-slider"
          "group/audio-input-and-slider"
          "custom/notification"
        ];
        "backlight/slider" = {
          min = 0;
          max = 100;
          orientation = "horizontal";
        };
        backlight = {
          device = "intel_backlight";
          format = "{icon} {percent}%";
          format-icons = ["󰃞" "󰃟" "󰃠"];
          on-click = "brightnessctl set 100%";
          on-scroll-up = "brightnessctl set 1%+";
          on-scroll-down = "brightnessctl set 1%-";
          min-length = 6;
        };
        battery = {
          states = {
            good = 95;
            warning = 30;
            critical = 20;
          };
          format = "{icon}  {capacity}%";
          format-charging = " {capacity}%";
          format-plugged = " {capacity}%";
          format-alt = "{time} {icon}";
          format-icons = ["" "" "" "" ""];
          tooltip = true;
          tooltip-format = "time to {timeTo}\ncycles: {cycles} | health: {health}";
        };
        bluetooth = {
          format = " {status}";
          format-disabled = "";
          format-connected = " {num_connections} connected";
          on-click = "bash ${toggle-bluetooth}";
          tooltip-format = "name: {controller_alias} connections: {num_connections}\naddr: {controller_address}";
          tooltip-format-connected = "name: {controller_alias} connections: {num_connections}\naddr: {controller_address}\nconnected to: {device_enumerate}";
          tooltip-format-enumerate-connected = "{device_alias}\naddr: {device_address}";
        };
        cpu = {
          interval = 1;
          format = "{avg_frequency} GHz   {usage}%";
          min-length = 15;
          max-length = 20;
          on-click = "kitty btop";
        };
        cava = {
          cava_config = "/home/felix/.config/cava/config";
          framerate = 30;
          sensitivity = 1;
          bars = 14;
          lower_cutoff_freq = 50;
          higher_cutoff_freq = 10000;
          hide_on_silence = false;
          method = "pulse";
          source = "auto";
          stereo = true;
          reverse = false;
          bar_delimiter = 0;
          monstercat = false;
          waves = true;
          noise_reduction = 0.77;
          input_delay = 2;
          format-icons = ["▁" "▂" "▃" "▄" "▅" "▆" "▇" "█"];
          actions = {
            on-click-right = "mode";
          };
          on-click = "kitty cava";
        };
        clock = {
          interval = 60;
          tooltip = true;
          format = " {:%H:%M   %d/%m/%y}";
          tooltip-format = "<tt><big>{calendar}</big></tt>";
          on-click = "firefox -new-window https://calendar.google.com/calendar/u/1/r";
        };
        disk = {
          interval = 30;
          format = "{percentage_free}% remaining on {path}";
          path = "/";
          on-click = "kitty sh -c \"sudo du -h --max-depth=1 / | less\"";
        };
        "hyprland/workspaces" = {
          format = "{}";
          all-outputs = false;
          show-special = true;
        };
        "hyprland/window" = {
          format = "{}";
        };
        image = {
          path = "/home/felix/.config/waybar/images/nixos-baw.png";
          on-click = "kitty";
        };
        keyboard-state = {
          numlock = true;
          capslock = true;
          format = "{name} {icon}";
          format-icons = {
            locked = "";
            unlocked = "";
          };
        };
        memory = {
          interval = 1;
          format = "{used:.2f} GiB ";
          min-length = 11;
          max-length = 15;
          on-click = "kitty btop";
          tooltip-format = "using {percentage}% of {total:.2f}GiB memory\nusing {swapPercentage}% of {swapTotal:.2f}GiB swap";
        };
        network = {
          interval = 30;
          tooltip-format = "ip: {ipaddr}\nssid: {essid}\nsig strength: {signalStrength}\nfreq: {frequency}\nup: {bandwidthUpBytes}\ndown: {bandwidthDownBytes}";
          on-click = "ip a";
        };
        pulseaudio = {
          format = "{icon}";
          format-muted = "";
          on-click = "amixer set Master toggle";
          on-scroll-up = "amixer set Master 1%+";
          on-scroll-down = "amixer set Master 1%-";
          scroll-step = 5;
          format-icons = {
            headphone = "";
            hands-free = "";
            headset = "";
            phone = "";
            portable = "";
            car = "";
            default = ["" "" ""];
          };
        };
        "pulseaudio#microphone" = {
          format = "{format_source}";
          format-source = "";
          format-source-muted = "";
          on-click = "amixer set Capture toggle";
          on-scroll-up = "amixer set Capture 1%+";
          on-scroll-down = "amixer set Capture 1%-";
          scroll-step = 5;
        };
        temperature = {
          interval = 1;
          hwmon-path-abs = "/sys/devices/platform/coretemp.0/hwmon/";
          input-filename = "temp1_input";
          format = "{temperatureC}°C ";
          min-length = 6;
          max-length = 8;
          on-click = "kitty btop";
          tooltip-format = "{temperatureC}°C\n{temperatureF}°F\n{temperatureK}°K";
        };
        "custom/notification" = {
          tooltip = false;
          format = "{icon}";
          format-icons = {
            notification = "󰂚";
            none = "󰂜";
            dnd-notification = "󰂛";
            dnd-none = "󰪑";
          };
          return-type = "json";
          exec = "swaync-client -swb";
          on-click = "swaync-client -t -sw";
          on-click-right = "swaync-client -d -sw";
          escape = true;
        };
        tray = {
          icon-size = 13;
          spacing = 10;
        };
        user = {
          interval = 1;
          format = "{user}; uptime: {work_H}:{work_M}:{work_S}";
        };
        "pulseaudio/slider" = {
          min = 0;
          max = 100;
          orientation = "horizontal";
        };
        "pulseaudio/slider#microphone" = {
          min = 0;
          max = 100;
          orientation = "horizontal";
          target = "source";
        };
        "group/audio-output-and-slider" = {
          orientation = "horizontal";
          modules = [
            "pulseaudio"
            "pulseaudio/slider"
          ];
          drawer = {
            transition-duration = 500;
          };
        };
        "group/audio-input-and-slider" = {
          orientation = "horizontal";
          modules = [
            "pulseaudio#microphone"
            "pulseaudio/slider#microphone"
          ];
          drawer = {
            transition-duration = 500;
          };
        };
        "group/backlight-and-slider" = {
          orientation = "horizontal";
          modules = [
            "backlight"
            "backlight/slider"
          ];
          drawer = {
            transition-duration = 500;
          };
        };
        "group/hardware" = {
          orientation = "horizontal";
          modules = [
            "group/hardware-always-visible"
            "cpu"
            "network"
            "disk"
          ];
          drawer = {
            transition-duration = 500;
          };
        };
        "group/hardware-always-visible" = {
          orientation = "horizontal";
          modules = [
            "temperature"
            "memory"
          ];
        };
        "group/logo-user" = {
          orientation = "horizontal";
          modules = [
            "image"
            "user"
          ];
          drawer = {
            transition-duration = 500;
          };
        };
      };
    };
    style = ''
      @define-color bg       #000000;
      @define-color fg       #ededed;
      @define-color muted    #a1a1a1;
      @define-color faint    #6b6b6b;
      @define-color success  #3fb950;
      @define-color warn     #f0a040;
      @define-color danger   #ff6369;

      * {
          border: none;
          border-radius: 0;
          font-family: "GeistMono Nerd Font Propo", "GeistMono Nerd Font", monospace;
          font-size: 13px;
          font-weight: 500;
          min-height: 0;
          box-shadow: none;
          text-shadow: none;
      }

      window#waybar {
          background: transparent;
          color: @fg;
      }

      /* ── Floating glass pills ─────────────────────── */
      .modules-left,
      .modules-center,
      .modules-right {
          background: rgba(28, 28, 28, 0.42);
          border: 1px solid rgba(255, 255, 255, 0.10);
          border-radius: 9999px;
          box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.20), 0 1px 2px rgba(0, 0, 0, 0.5);
          margin: 6px 6px 0 6px;
          padding: 0 6px;
      }

      /* ── Modules: plain text inside the pill ──────── */
      #image, #user, #temperature, #memory, #cpu, #network, #disk,
      #clock, #window, #tray, #battery, #bluetooth, #keyboard-state, #cava,
      #backlight, #pulseaudio, #custom-notification {
          background: transparent;
          color: @fg;
          border: 1px solid transparent;
          border-radius: 9999px;
          padding: 3px 10px;
          margin: 4px 1px;
          transition: all 0.2s ease;
      }

      #image:hover, #user:hover, #temperature:hover, #memory:hover, #cpu:hover,
      #network:hover, #disk:hover, #clock:hover, #window:hover, #battery:hover,
      #bluetooth:hover, #keyboard-state:hover, #cava:hover, #backlight:hover,
      #pulseaudio:hover, #custom-notification:hover {
          background: rgba(36, 36, 36, 0.65);
          border-color: rgba(255, 255, 255, 0.18);
      }

      /* Secondary metadata drops to muted, never smaller. */
      #user, #cpu, #network, #disk {
          color: @muted;
      }

      #custom-notification:active {
          background: rgba(255, 255, 255, 0.06);
      }

      /* ── Workspaces: active is the off-white primary pill ── */
      #workspaces {
          margin: 4px 2px;
          padding: 0;
      }
      #workspaces button {
          background: transparent;
          border: 1px solid transparent;
          border-radius: 9999px;
          margin: 0 2px;
          padding: 1px 9px;
          min-width: 0;
          transition: all 0.2s ease;
      }
      #workspaces button label {
          color: @muted;
      }
      #workspaces button:hover {
          background: rgba(36, 36, 36, 0.65);
          border-color: rgba(255, 255, 255, 0.18);
      }
      #workspaces button:hover label {
          color: @fg;
      }
      #workspaces button.active {
          background: @fg;
          border-color: @fg;
      }
      #workspaces button.active label {
          color: @bg;
          font-weight: 600;
      }
      #workspaces button.special label,
      #workspaces button.empty label {
          color: @faint;
      }
      #workspaces button.urgent {
          border-color: @danger;
      }
      #workspaces button.urgent label {
          color: @danger;
      }

      /* ── Status: colour only where it means something ── */
      #battery.charging,
      #battery.plugged {
          color: @success;
      }
      #battery.warning:not(.charging) {
          color: @warn;
      }
      #battery.critical:not(.charging) {
          color: @danger;
      }
      #pulseaudio.muted,
      #pulseaudio.microphone.source-muted {
          color: @faint;
      }
      #temperature.critical {
          color: @danger;
      }

      /* ── Sliders: thin hairline track, off-white fill ── */
      #backlight-slider,
      #pulseaudio-slider {
          background: transparent;
          padding: 0 8px 0 2px;
          margin: 4px 0;
      }
      #backlight-slider slider,
      #pulseaudio-slider slider {
          min-height: 0;
          min-width: 0;
          opacity: 0;
          background: none;
          border: none;
          box-shadow: none;
      }
      #backlight-slider trough,
      #pulseaudio-slider trough {
          min-height: 4px;
          min-width: 72px;
          border-radius: 9999px;
          background: rgba(255, 255, 255, 0.06);
          border: 1px solid rgba(255, 255, 255, 0.10);
      }
      #backlight-slider highlight,
      #pulseaudio-slider highlight {
          min-width: 4px;
          border-radius: 9999px;
          background: @fg;
          border: none;
      }

      /* ── Tray ─────────────────────────────────────── */
      #tray > .needs-attention {
          border-bottom: 1px solid @warn;
      }

      /* ── Tooltips & menus: glass-strong panel ─────── */
      tooltip,
      menu {
          background: rgba(24, 24, 24, 0.78);
          border: 1px solid rgba(255, 255, 255, 0.10);
          border-radius: 12px;
          color: @fg;
      }
      tooltip label,
      menu label {
          color: @fg;
      }
      menuitem {
          border-radius: 6px;
          padding: 4px 8px;
      }
      menuitem:hover {
          background: rgba(255, 255, 255, 0.10);
      }
    '';
  };
}
