{ lib, pkgs, ... }:
{
  # If we have legacy, non generated files, rename them to bak instead of failing
  home-manager.backupFileExtension = "bak";

  # Users who's home we want to configure
  home-manager.users.felix = {
    home.stateVersion = "23.05";
    # force wayland for qt Apps like keepassxc
    home.sessionVariables = {
      QT_QPA_PLATFORM = "wayland";
    };
    
    nixpkgs.config.allowUnfree = true;

    xdg.portal.config.common.default = "*";
    # use yazi in kitty for file open/save dialogs
    xdg.portal.extraPortals = [ pkgs.xdg-desktop-portal-termfilechooser ];
    xdg.portal.config.hyprland = {
      default = [ "hyprland" "gtk" ];
      "org.freedesktop.impl.portal.FileChooser" = [ "termfilechooser" ];
    };
    xdg.configFile."xdg-desktop-portal-termfilechooser/config".text = ''
      [filechooser]
      cmd=${pkgs.xdg-desktop-portal-termfilechooser}/share/xdg-desktop-portal-termfilechooser/yazi-wrapper.sh
      default_dir=$HOME
      env=TERMCMD=kitty --title filechooser
      open_mode=suggested
      save_mode=last
    '';

    imports = [
      ./larpaper.nix
      ./rofi.nix
      ./hyprshell.nix
      ./swayidle.nix
      ./swaync.nix
      ./hyprlock.nix
      ./swaylock-video.nix
      ./fastfetch.nix
      ./kitty.nix
      ./claude-code.nix
      ./waybar/waybar.nix
      ./hyprland.nix
      ./cursor.nix
      ./keepassxc.nix
      ./direnv.nix
      ./vscode.nix
      ./yazi.nix
      ./momentumd.nix
    ] ++ (if builtins.pathExists ./git-personal.nix then [ ./git-personal.nix ] else []);
    
    programs.bash = {
      enable = true;
      historySize = 100000;
      historyFileSize = 200000;
      shellAliases = {
        rebuild = "sudo nixos-rebuild switch --flake /home/felix/nixos-config/";
        nix-dev-init = "cp /home/felix/nixos-config/templates/rust/flake.nix . && echo 'use flake' > .envrc && git add flake.nix .envrc && direnv allow";
        shsh = "start-hyprland";
        # is this cool?
        tpwgen = "nix-shell -p pwgen --run 'pwgen'";
      };
      initExtra = ''
        if [ "$TERM" = "xterm-kitty" ]; then
          fastfetch
          PS1="\n\[\033[01;34m\]<\w> $\[\033[00m\] "
        fi

        bind '"\e[5~": history-search-backward'
        bind '"\e[6~": history-search-forward'
      '';
    };

    programs.git = {
      enable = true;
      settings.user.name = "fmotzet";
    };
    # Cava audio visualizer
    programs.cava = {
      enable = true;
      settings = {
        general.live-config = 1;
        general.framerate = 60;
        general.autosens = 1;
        general.bar_width = 1;
        general.sleep_timer = 10;
        output.orientation = "top";
        smoothing.noise_reduction = 88;
        color = {
            foreground = "'#FFFFFF'";
        };
      };
    };
    # btop process and system monitor
    programs.btop = {
      enable = true;
      settings = {
        color_theme = "Default";
        theme_background = false;
        graph_symbol = "braille";
        update_ms = 2000;
        proc_sorting = "memory";
        proc_tree = "true";
      };
    };
    # discord chat client
    programs.discord = {
      enable = true;
      settings = {
        SKIP_HOST_UPDATE = true;
      };
    };
    # hyprshot screenshot tool
    programs.hyprshot = {
      enable = true;
      saveLocation = "screenshots";
    };
    # mullvad vpn client
    programs.mullvad-vpn = {
      enable = true;
    };
    # gui app for network manager
    services.network-manager-applet = {
      enable = true;
    };
    # playerctl media controller
    services.playerctld = {
      enable = true;
    };
    # ripgrep search tool
    programs.ripgrep = {
      enable = true;
    };
    # spotify media player
    programs.spotify-player = {
      enable = true;
    };
    # brave browser with dark mode
    programs.brave = {
      enable = true;
      commandLineArgs = [
        "--force-dark-mode"
        "--enable-features=WebUIDarkMode"
      ];
      # some programs want to register themselfes to navive MessagingHost (like KeepassXC) however HM wants to manage the nativeMessagingHosts itself
      # so we need to force the nativeMessagingHosts to be empty to avoid conflicts. See https://github.com/nix-community/home-manager/pull/6515 
      nativeMessagingHosts = lib.mkForce [ ];
    };
    #default xdg mimeApps
    xdg.mimeApps = {
      enable = true;
      defaultApplications = {
        "x-scheme-handler/http" = [ "brave-browser.desktop" ];
        "x-scheme-handler/https" = [ "brave-browser.desktop" ];
        "text/html" = [ "brave-browser.desktop" ];
        "x-scheme-handler/mailto" = [ "brave-browser.desktop" ];
        "x-scheme-handler/claude-cli" = [ "claude-code-url-handler.desktop" ];
        "x-scheme-handler/web+msteams" = [ "teams-for-linux.desktop" ];
      };
    };
    services.awww = {
      enable = true;
    };
    # teams-for-linux flipped followSystemTheme to default true (upstream #2566).
    xdg.configFile."teams-for-linux/config.json".text = builtins.toJSON {
      appearance.followSystemTheme = false;
    };
  };
}

