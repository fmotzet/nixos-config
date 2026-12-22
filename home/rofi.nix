{ ... }:
let
  mkLiteral = value: { _type = "literal"; inherit value; };
in {
  programs.rofi = {
    enable = true;
    settings = {
      show-icons = true;
      display-drun = "";
      display-window = "";
      drun-display-format = "{name}";
      disable-history = false;
      click-to-exit = true;
      font = "GeistMono Nerd Font Propo 12";
    };
    theme = {
      "*" = {
        bg = mkLiteral "#000000";
        fg = mkLiteral "#ededed";
        muted = mkLiteral "#a1a1a1";
        faint = mkLiteral "#6b6b6b";
        hairline = mkLiteral "rgba(255, 255, 255, 0.10)";
        hairline-strong = mkLiteral "rgba(255, 255, 255, 0.18)";
        glass = mkLiteral "rgba(28, 28, 28, 0.42)";
        glass-strong = mkLiteral "rgba(24, 24, 24, 0.78)";
        glass-hover = mkLiteral "rgba(36, 36, 36, 0.65)";
        danger = mkLiteral "#ff6369";
        background-color = mkLiteral "transparent";
        text-color = mkLiteral "@fg";
      };
      # Dialog = card: glass-strong, 1px hairline, 16px radius.
      "window" = {
        transparency = "real";
        background-color = mkLiteral "@glass-strong";
        border = mkLiteral "1px";
        border-color = mkLiteral "@hairline";
        border-radius = mkLiteral "16px";
        width = mkLiteral "800px";
        location = mkLiteral "center";
        anchor = mkLiteral "center";
        padding = 0;
      };
      "mainbox" = {
        enabled = true;
        spacing = mkLiteral "12px";
        children = map mkLiteral [ "inputbar" "listview" ];
        padding = mkLiteral "14px";
      };
      # Search pill with a keyboard hint.
      "inputbar" = {
        enabled = true;
        spacing = mkLiteral "10px";
        padding = mkLiteral "10px 16px";
        background-color = mkLiteral "@glass";
        border = mkLiteral "1px";
        border-color = mkLiteral "@hairline";
        border-radius = mkLiteral "999px";
        children = map mkLiteral [ "prompt" "entry" "textbox-hint" ];
      };
      "prompt" = {
        enabled = true;
        text-color = mkLiteral "@muted";
        vertical-align = mkLiteral "0.5";
      };
      "entry" = {
        enabled = true;
        text-color = mkLiteral "@fg";
        cursor = mkLiteral "text";
        placeholder = "Search apps";
        placeholder-color = mkLiteral "@faint";
        vertical-align = mkLiteral "0.5";
      };
      "textbox-hint" = {
        expand = false;
        content = "esc";
        text-color = mkLiteral "@faint";
        padding = mkLiteral "1px 7px";
        border = mkLiteral "1px";
        border-color = mkLiteral "@hairline";
        border-radius = mkLiteral "6px";
        vertical-align = mkLiteral "0.5";
      };
      "listview" = {
        enabled = true;
        columns = 2;
        lines = 8;
        cycle = true;
        dynamic = true;
        scrollbar = false;
        layout = mkLiteral "vertical";
        reverse = false;
        fixed-height = true;
        fixed-columns = true;
        spacing = mkLiteral "4px";
        cursor = "default";
      };
      "element" = {
        enabled = true;
        spacing = mkLiteral "12px";
        padding = mkLiteral "8px 12px";
        border = mkLiteral "1px";
        border-color = mkLiteral "transparent";
        border-radius = mkLiteral "12px";
        background-color = mkLiteral "transparent";
        text-color = mkLiteral "@fg";
        cursor = mkLiteral "pointer";
      };
      "element normal.normal" = {
        background-color = mkLiteral "transparent";
        text-color = mkLiteral "@fg";
      };
      "element alternate.normal" = {
        background-color = mkLiteral "transparent";
        text-color = mkLiteral "@fg";
      };
      "element selected.normal" = {
        background-color = mkLiteral "@glass-hover";
        border-color = mkLiteral "@hairline-strong";
        text-color = mkLiteral "@fg";
      };
      "element normal.active" = {
        text-color = mkLiteral "@muted";
      };
      "element selected.active" = {
        background-color = mkLiteral "@glass-hover";
        border-color = mkLiteral "@hairline-strong";
        text-color = mkLiteral "@fg";
      };
      "element normal.urgent" = {
        text-color = mkLiteral "@danger";
      };
      "element selected.urgent" = {
        background-color = mkLiteral "@glass-hover";
        border-color = mkLiteral "@danger";
        text-color = mkLiteral "@danger";
      };
      "element-icon" = {
        background-color = mkLiteral "transparent";
        text-color = mkLiteral "inherit";
        size = mkLiteral "28px";
        cursor = mkLiteral "inherit";
      };
      "element-text" = {
        background-color = mkLiteral "transparent";
        text-color = mkLiteral "inherit";
        cursor = mkLiteral "inherit";
        vertical-align = mkLiteral "0.5";
        horizontal-align = mkLiteral "0.0";
      };
      "message" = {
        padding = mkLiteral "8px 12px";
        border-radius = mkLiteral "12px";
        background-color = mkLiteral "@glass";
      };
      "textbox" = {
        text-color = mkLiteral "@muted";
      };
    };
  };
}
