{ ... }:
{
  programs.kitty = {
    enable = true;
    font = {
      # Geist Mono, strictly fixed-width Nerd Font build.
      name = "GeistMono Nerd Font Mono";
      size = 11.0;
    };
    settings = {
      cursor_shape = "underline";
      scrollback_lines = 20000;
      strip_trailing_spaces = "smart";
      enable_audio_bell = false;
      confirm_os_window_close = 0;
      tab_bar_style = "powerline";
      tab_bar_min_tabs = 1;
      tab_powerline_style = "round";
      tab_title_template = "{title}{' :{}:'.format(num_windows) if num_windows > 1 else ''}";
      background_opacity = "0.9";
      remember_window_size = "no";
      cursor_trail = 3;
      cursor_trail_decay = "0.2 0.5";
      window_padding_width = 6;

      # Monochrome chrome; hues only where the terminal needs ANSI colours,
      foreground = "#ededed";
      background = "#000000";
      selection_foreground = "#ededed";
      selection_background = "#2e2e2e";
      cursor = "#ededed";
      cursor_text_color = "#000000";
      url_color = "#a1a1a1";

      active_border_color = "#6b6b6b";
      inactive_border_color = "#1c1c1c";
      bell_border_color = "#ff6369";

      # Tabs: active = off-white pill, inactive = muted text on glass grey.
      tab_bar_background = "#000000";
      tab_bar_margin_color = "#000000";
      active_tab_foreground = "#000000";
      active_tab_background = "#ededed";
      active_tab_font_style = "bold";
      inactive_tab_foreground = "#a1a1a1";
      inactive_tab_background = "#1c1c1c";
      inactive_tab_font_style = "normal";

      mark1_foreground = "#000000";
      mark1_background = "#52a9ff";
      mark2_foreground = "#000000";
      mark2_background = "#f0a040";
      mark3_foreground = "#000000";
      mark3_background = "#ff6369";

      # black / grey ladder
      color0 = "#1c1c1c";
      color8 = "#6b6b6b";
      # red (danger)
      color1 = "#ff6369";
      color9 = "#ff8b8f";
      # green (success)
      color2 = "#3fb950";
      color10 = "#56d364";
      # yellow (warn / sev-medium)
      color3 = "#f0a040";
      color11 = "#f5d90a";
      # blue (series-1 / sev-low)
      color4 = "#338ced";
      color12 = "#52a9ff";
      # magenta (quiet violet to complete the ANSI set)
      color5 = "#b48cf2";
      color13 = "#cdb3f7";
      # cyan (series-3)
      color6 = "#00a888";
      color14 = "#00b894";
      # white (muted / fg)
      color7 = "#a1a1a1";
      color15 = "#ededed";
    };
  };
}
