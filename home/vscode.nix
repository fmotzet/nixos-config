{ pkgs, ... }:
let
  # near-black steps; hairlines stay as white alpha.
  bg = "#000000";
  surface = "#141414";        # widgets, menus, inputs (glass-strong on black)
  fg = "#ededed";
  muted = "#a1a1a1";
  faint = "#6b6b6b";
  hairline = "#ffffff1a";
  hairlineStrong = "#ffffff2e";
  success = "#3fb950";
  warn = "#f0a040";
  danger = "#ff6369";
  info = "#52a9ff";
  mono = "'GeistMono Nerd Font Mono', monospace";
in
{
  programs.vscode = {
    enable = true;
    profiles.default = {
      enableUpdateCheck = false;
      enableExtensionUpdateCheck = false;

      userSettings = {
        "[nix]"."editor.tabSize" = 2;
        "editor.fontSize" = 14;
        "workbench.sideBar.location" = "right";
        "git.autofetch" = true;
        "workbench.colorTheme" = "Dark Modern";

        "editor.fontFamily" = mono;
        "terminal.integrated.fontFamily" = mono;
        "editor.cursorStyle" = "line";
        "editor.cursorBlinking" = "smooth";

        # Syntax colours stay Dark Modern
        "workbench.colorCustomizations" = {
          "foreground" = fg;
          "descriptionForeground" = muted;
          "disabledForeground" = faint;
          "focusBorder" = hairlineStrong;
          "contrastBorder" = "#00000000";
          "widget.border" = hairline;
          "widget.shadow" = "#00000080";
          "sash.hoverBorder" = hairlineStrong;
          "textLink.foreground" = fg;
          "textLink.activeForeground" = "#ffffff";
          "progressBar.background" = fg;

          # Editor
          "editor.background" = bg;
          "editor.foreground" = fg;
          "editorCursor.foreground" = fg;
          "editor.lineHighlightBackground" = "#ffffff0a";
          "editor.lineHighlightBorder" = "#00000000";
          "editor.selectionBackground" = hairlineStrong;
          "editor.inactiveSelectionBackground" = "#ffffff14";
          "editor.selectionHighlightBackground" = "#ffffff14";
          "editor.wordHighlightBackground" = "#ffffff14";
          "editor.findMatchBackground" = "#ffffff40";
          "editor.findMatchHighlightBackground" = "#ffffff1f";
          "editorLineNumber.foreground" = faint;
          "editorLineNumber.activeForeground" = fg;
          "editorIndentGuide.background1" = "#ffffff0f";
          "editorIndentGuide.activeBackground1" = hairlineStrong;
          "editorWhitespace.foreground" = hairline;
          "editorRuler.foreground" = hairline;
          "editorBracketMatch.background" = "#00000000";
          "editorBracketMatch.border" = hairlineStrong;
          "editorOverviewRuler.border" = "#00000000";
          "editorGutter.background" = bg;
          "minimap.background" = bg;
          "breadcrumb.foreground" = faint;
          "breadcrumb.focusForeground" = fg;
          "breadcrumb.activeSelectionForeground" = fg;
          "editorWidget.background" = surface;
          "editorWidget.border" = hairline;
          "editorSuggestWidget.background" = surface;
          "editorSuggestWidget.border" = hairline;
          "editorSuggestWidget.selectedBackground" = hairline;
          "editorHoverWidget.background" = surface;
          "editorHoverWidget.border" = hairline;

          # Tabs
          "editorGroupHeader.tabsBackground" = bg;
          "editorGroupHeader.tabsBorder" = hairline;
          "editorGroup.border" = hairline;
          "tab.activeBackground" = bg;
          "tab.activeForeground" = fg;
          "tab.activeBorder" = "#00000000";
          "tab.activeBorderTop" = fg;
          "tab.inactiveBackground" = bg;
          "tab.inactiveForeground" = faint;
          "tab.hoverBackground" = surface;
          "tab.border" = bg;
          "tab.unfocusedActiveBorderTop" = faint;

          # Bars and panels
          "titleBar.activeBackground" = bg;
          "titleBar.inactiveBackground" = bg;
          "titleBar.activeForeground" = muted;
          "titleBar.inactiveForeground" = faint;
          "titleBar.border" = hairline;
          "activityBar.background" = bg;
          "activityBar.foreground" = fg;
          "activityBar.inactiveForeground" = faint;
          "activityBar.border" = hairline;
          "activityBar.activeBorder" = fg;
          "activityBarBadge.background" = fg;
          "activityBarBadge.foreground" = bg;
          "sideBar.background" = bg;
          "sideBar.foreground" = muted;
          "sideBar.border" = hairline;
          "sideBarTitle.foreground" = muted;
          "sideBarSectionHeader.background" = bg;
          "sideBarSectionHeader.foreground" = muted;
          "sideBarSectionHeader.border" = hairline;
          "panel.background" = bg;
          "panel.border" = hairline;
          "panelTitle.activeForeground" = fg;
          "panelTitle.activeBorder" = fg;
          "panelTitle.inactiveForeground" = faint;
          "statusBar.background" = bg;
          "statusBar.foreground" = muted;
          "statusBar.border" = hairline;
          "statusBar.noFolderBackground" = bg;
          "statusBar.debuggingBackground" = warn;
          "statusBar.debuggingForeground" = bg;
          "statusBarItem.hoverBackground" = hairline;
          "statusBarItem.remoteBackground" = surface;
          "statusBarItem.remoteForeground" = fg;

          # Lists, inputs, buttons (primary = off-white pill)
          "list.activeSelectionBackground" = hairline;
          "list.activeSelectionForeground" = fg;
          "list.inactiveSelectionBackground" = "#ffffff0f";
          "list.hoverBackground" = "#ffffff0a";
          "list.focusOutline" = hairlineStrong;
          "list.highlightForeground" = "#ffffff";
          "list.focusHighlightForeground" = "#ffffff";
          "tree.indentGuidesStroke" = hairline;
          "input.background" = surface;
          "input.border" = hairline;
          "input.foreground" = fg;
          "input.placeholderForeground" = faint;
          "inputOption.activeBorder" = fg;
          "dropdown.background" = surface;
          "dropdown.border" = hairline;
          "button.background" = fg;
          "button.foreground" = bg;
          "button.hoverBackground" = "#ffffff";
          "button.secondaryBackground" = surface;
          "button.secondaryForeground" = fg;
          "button.secondaryHoverBackground" = "#1c1c1c";
          "badge.background" = fg;
          "badge.foreground" = bg;
          "checkbox.background" = surface;
          "checkbox.border" = hairline;
          "quickInput.background" = surface;
          "quickInputList.focusBackground" = hairline;
          "quickInputList.focusForeground" = fg;
          "menu.background" = surface;
          "menu.border" = hairline;
          "menu.selectionBackground" = hairline;
          "menu.separatorBackground" = hairline;
          "notifications.background" = surface;
          "notifications.border" = hairline;
          "notificationCenterHeader.background" = surface;
          "scrollbarSlider.background" = "#ffffff14";
          "scrollbarSlider.hoverBackground" = "#ffffff24";
          "scrollbarSlider.activeBackground" = hairlineStrong;
          "scrollbar.shadow" = "#00000000";

          # Status colours: meaning only
          "editorError.foreground" = danger;
          "editorWarning.foreground" = warn;
          "editorInfo.foreground" = info;
          "errorForeground" = danger;
          "gitDecoration.addedResourceForeground" = success;
          "gitDecoration.untrackedResourceForeground" = success;
          "gitDecoration.modifiedResourceForeground" = warn;
          "gitDecoration.deletedResourceForeground" = danger;
          "gitDecoration.conflictingResourceForeground" = danger;
          "gitDecoration.ignoredResourceForeground" = faint;
          "editorGutter.addedBackground" = success;
          "editorGutter.modifiedBackground" = warn;
          "editorGutter.deletedBackground" = danger;

          # Integrated terminal (same ANSI set as kitty)
          "terminal.background" = bg;
          "terminal.foreground" = fg;
          "terminalCursor.foreground" = fg;
          "terminal.selectionBackground" = "#2e2e2e";
          "terminal.ansiBlack" = "#1c1c1c";
          "terminal.ansiBrightBlack" = faint;
          "terminal.ansiRed" = danger;
          "terminal.ansiBrightRed" = "#ff8b8f";
          "terminal.ansiGreen" = success;
          "terminal.ansiBrightGreen" = "#56d364";
          "terminal.ansiYellow" = warn;
          "terminal.ansiBrightYellow" = "#f5d90a";
          "terminal.ansiBlue" = "#338ced";
          "terminal.ansiBrightBlue" = info;
          "terminal.ansiMagenta" = "#b48cf2";
          "terminal.ansiBrightMagenta" = "#cdb3f7";
          "terminal.ansiCyan" = "#00a888";
          "terminal.ansiBrightCyan" = "#00b894";
          "terminal.ansiWhite" = muted;
          "terminal.ansiBrightWhite" = fg;
        };

        "extensions.autoUpdate" = "off";
        "telemetry.telemetryLevel" = "off";
        "update.showReleaseNotes" = false;
        "workbench.enableExperiments" = false;
        "workbench.settings.enableNaturalLanguageSearch" = false;
        "sonarlint.pathToNodeExecutable" = "${pkgs.nodejs}/bin/node";
      };

      extensions = with pkgs.vscode-extensions; [
        anthropic.claude-code
        sonarsource.sonarlint-vscode
      ];
    };
  };
}
