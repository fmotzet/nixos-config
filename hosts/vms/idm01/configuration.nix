{ config, lib, pkgs, ... }:

let
  secrets = "/var/lib/kanidm-secrets";
in
{
  imports = [
    ./hardware-configuration.nix
    ../../../system/users.nix
    ../shared.nix
  ];

  boot.loader.grub.enable = true;
  boot.loader.grub.device = "/dev/sda";

  networking.hostName = "idm01";
  networking.networkmanager.enable = true;

  time.timeZone = "Europe/Berlin";

  i18n.defaultLocale = "en_US.UTF-8";
  console.keyMap = "de";

  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  environment.systemPackages = with pkgs; [
    git
    vim
    wget
    htop
    openssl
    wireguard-tools
  ];

  # --- Kanidm ---
  services.kanidm = {
    # Versioned package is mandatory. Upgrade ONE minor at a time (1.12 -> 1.13 -> ...), never skip.
    # withSecretProvisioning is needed for the *PasswordFile / basicSecretFile options below.
    package = pkgs.kanidmWithSecretProvisioning_1_12;

    server.enable = true;
    server.settings = {
      domain = "login.motzfix.com";
      origin = "https://login.motzfix.com";
      bindaddress = "0.0.0.0:8443";
      tls_chain = "${secrets}/chain.pem";
      tls_key = "${secrets}/key.pem";
      http_client_address_info.x-forward-for = [ "10.0.0.1" ];
      online_backup = {
        path = "/var/lib/kanidm/backups";
        schedule = "00 03 * * *";
        versions = 7;
      };
    };

    client.enable = true;
    client.settings.uri = "https://login.motzfix.com";

    provision = {
      enable = true;
      adminPasswordFile = "${secrets}/admin_pw";
      idmAdminPasswordFile = "${secrets}/idm_admin_pw";
      extraJsonFile = "${secrets}/provision.json"; # persons + memberships, merged at runtime

      groups = lib.genAttrs [
        "motzfix.admins" 
        "motzfix.workout"
        "motzfix.list"
        "motzfix.pot"
        "motzfix.audit"
        "motzfix.jellyfin"
        "motzfix.dawarich"
        "motzfix.git"
        "motzfix.job"
        "motzfix.immich"
      ] (_: { overwriteMembers = false; });

      # One OIDC client per app. The redirect URL must match APP_URL/api/auth/callback exactly.
      systems.oauth2 =
        let
          app = name: host: group: {
            displayName = name;
            imageFile = ./logos/${name}.svg; # app tile on the Kanidm apps page
            originUrl = "https://${host}/api/auth/callback";
            originLanding = "https://${host}";
            preferShortUsername = true; # preferred_username = "alice", not the SPN
            # Only members of the group get a token at all; the apps read roles from the groups claim.
            scopeMaps.${group} = [ "openid" "profile" "email" "groups" ];
          };
        in
        {
          motzworkout = app "motzworkout" "workout.motzfix.com" "motzfix.workout";
          motzlist = app "motzlist" "list.motzfix.com" "motzfix.list";
          motzpot = app "motzpot" "pot.motzfix.com" "motzfix.pot";
          motzaudit = app "motzaudit" "audit.motzfix.com" "motzfix.audit";
          motzjob = app "motzjob" "job.motzfix.com" "motzfix.job";

          # TV/phone apps keep Jellyfin's own passwords or Quick Connect.
          jellyfin = {
            displayName = "Jellyfin";
            imageFile = ./logos/jellyfin.svg;
            originUrl = [
              "https://motzfix.com/sso/OID/redirect/kanidm"
              "https://motzfix.com/sso/OID/r/kanidm"
            ];
            originLanding = "https://motzfix.com/sso/OID/start/kanidm";
            preferShortUsername = true;
            scopeMaps."motzfix.jellyfin" = [ "openid" "profile" "email" "groups" ];
          };

          # Dawarich matches accounts by email: each person's Kanidm mail must equal their Dawarich email.
          dawarich = {
            displayName = "Dawarich";
            imageFile = ./logos/dawarich.svg;
            originUrl = "https://dawarich.motzfix.com/users/auth/openid_connect/callback";
            originLanding = "https://dawarich.motzfix.com";
            preferShortUsername = true;
            scopeMaps."motzfix.dawarich" = [ "openid" "profile" "email" ];
          };

          forgejo = {
            displayName = "Forgejo";
            imageFile = ./logos/forgejo.svg;
            originUrl = "https://git.motzfix.com/user/oauth2/kanidm/callback";
            originLanding = "https://git.motzfix.com/user/oauth2/kanidm";
            preferShortUsername = true;
            allowInsecureClientDisablePkce = true;
            scopeMaps."motzfix.git" = [ "openid" "profile" "email" "groups" ];
          };

          # Immich links existing users by email. Set "Signing algorithm" to ES256 in Immich's OAuth settings
          # and use the mobile redirect override (the app's app.immich:/// scheme can't be registered here).
          immich = {
            displayName = "Immich";
            imageFile = ./logos/immich.svg;
            originUrl = [
              "https://immich.motzfix.com/auth/login"
              "https://immich.motzfix.com/user-settings"
              "https://immich.motzfix.com/api/oauth/mobile-redirect"
            ];
            originLanding = "https://immich.motzfix.com";
            preferShortUsername = true;
            scopeMaps."motzfix.immich" = [ "openid" "profile" "email" ];
          };

          # Local development of any of the apps: public client localhost redirects.
          motzdev = {
            displayName = "motz* local dev";
            public = true;
            enableLocalhostRedirects = true;
            originUrl = [
              "http://localhost:3000/api/auth/callback"
              "http://localhost:3001/api/auth/callback"
              "http://localhost:3002/api/auth/callback"
              "http://localhost:3008/api/auth/callback"
              "http://localhost:24690/api/auth/callback"
            ];
            originLanding = "http://localhost:3000";
            preferShortUsername = true;
            scopeMaps."motzfix.admins" = [ "openid" "profile" "email" "groups" ];
          };
        };
    };
  };

  systemd.tmpfiles.rules = [ "d ${secrets} 0750 root kanidm -" ];

  # --- WireGuard ---
  networking.wg-quick.interfaces.wg0.configFile = "/etc/wireguard/wg0.conf";

  systemd.services.wg-quick-wg0.serviceConfig = {
    Restart = "on-failure";
    RestartSec = 10;
  };
  systemd.services.wg0-watchdog = {
    description = "Restart wg0 if the tunnel is down or stale";
    after = [ "wg-quick-wg0.service" ];
    path = [ pkgs.wireguard-tools ];
    serviceConfig.Type = "oneshot";
    script = ''
      if ! wg show wg0 > /dev/null 2>&1; then
        echo "wg0 interface missing, restarting wg-quick-wg0"
        systemctl restart wg-quick-wg0.service
        exit 0
      fi

      now=$(date +%s)
      newest=0
      for hs in $(wg show wg0 latest-handshakes | cut -f2); do
        if [ "$hs" -gt "$newest" ]; then newest=$hs; fi
      done

      if [ "$newest" -eq 0 ] || [ $((now - newest)) -gt 300 ]; then
        echo "wg0 handshake stale (last: $newest), restarting wg-quick-wg0"
        systemctl restart wg-quick-wg0.service
      fi
    '';
  };

  systemd.timers.wg0-watchdog = {
    description = "Periodic wg0 tunnel health check";
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnBootSec = "2min";
      OnUnitActiveSec = "1min";
    };
  };

  services.openssh = {
    enable = true;
    settings.PasswordAuthentication = true;
  };

  networking.firewall.interfaces.wg0.allowedTCPPorts = [ 8443 ];

  system.stateVersion = "26.11";
}
