{ pkgs, ... }:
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
