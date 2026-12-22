{ lib, pkgs, ... }:
let
  # Chromium theme as an unpacked extension in the store, loaded at startup.
  # Colours from ~/projects/color-palett (dark): black frame, near-black
  # toolbar/active tab, glass-grey omnibox, fg → muted → faint text.
  # Applies on a full Brave restart (not when a window is already running).
  theme = pkgs.writeTextDir "manifest.json" (builtins.toJSON {
    manifest_version = 3;
    name = "Glass on black";
    version = "1.0";
    theme.colors = {
      frame = [ 0 0 0 ];
      frame_inactive = [ 0 0 0 ];
      frame_incognito = [ 0 0 0 ];
      frame_incognito_inactive = [ 0 0 0 ];
      background_tab = [ 0 0 0 ];
      background_tab_inactive = [ 0 0 0 ];
      toolbar = [ 20 20 20 ];
      tab_text = [ 237 237 237 ];
      tab_background_text = [ 161 161 161 ];
      tab_background_text_inactive = [ 107 107 107 ];
      bookmark_text = [ 161 161 161 ];
      toolbar_button_icon = [ 237 237 237 ];
      omnibox_background = [ 28 28 28 ];
      omnibox_text = [ 237 237 237 ];
      ntp_background = [ 0 0 0 ];
      ntp_header = [ 20 20 20 ];
      ntp_text = [ 237 237 237 ];
      ntp_link = [ 161 161 161 ];
    };
  });
in
{
  # brave browser with dark mode
  programs.brave = {
    enable = true;
    commandLineArgs = [
      "--force-dark-mode"
      "--enable-features=WebUIDarkMode"
      "--load-extension=${theme}"
    ];
    # some programs want to register themselfes to navive MessagingHost (like KeepassXC) however HM wants to manage the nativeMessagingHosts itself
    # so we need to force the nativeMessagingHosts to be empty to avoid conflicts. See https://github.com/nix-community/home-manager/pull/6515 
    nativeMessagingHosts = lib.mkForce [ ];
  };
}
