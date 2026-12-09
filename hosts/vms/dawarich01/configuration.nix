{ config, lib, pkgs, ... }:

let
  # Pinned on purpose: oci-containers only pulls missing images, so "latest" froze at whatever was pulled first
  dawarichImage = "freikin/dawarich:1.24.0";

  # The app runs from /var/app. Don't mount over /var/app/public: it holds the image's compiled assets.
  dawarichVolumes = [
    "/mnt/dawarich-data/storage:/var/app/storage"
    "/mnt/dawarich-data/watched:/var/app/tmp/imports/watched"
  ];

  # Login via motzlogin (Kanidm)
  oidcEnv = {
    OIDC_ISSUER = "https://login.motzfix.com/oauth2/openid/dawarich";
    OIDC_CLIENT_ID = "dawarich";
    OIDC_REDIRECT_URI = "https://dawarich.motzfix.com/users/auth/openid_connect/callback";
    OIDC_PROVIDER_NAME = "motzlogin";
    OIDC_PKCE_ENABLED = "true"; # Kanidm requires PKCE
    OIDC_AUTO_REGISTER = "true"; # Kanidm's motzfix.dawarich group decides who gets in
    ALLOW_EMAIL_PASSWORD_REGISTRATION = "false";
    ALLOW_EMAIL_PASSWORD_LOGIN = "true";
  };
in
{
  imports = [
    ./hardware-configuration.nix
    ../../../system/users.nix
    ../shared.nix
  ];

  boot.loader.grub.enable = true;
  boot.loader.grub.device = "/dev/sda";

  networking.hostName = "dawarich01";
  networking.networkmanager.enable = true;

  time.timeZone = "Europe/Berlin";

  i18n.defaultLocale = "en_US.UTF-8";
  console.keyMap = "de";

  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  nixpkgs.config.allowUnfree = true;

  environment.systemPackages = with pkgs; [
    git
    vim
    wget
    htop
    nfs-utils
    wireguard-tools
  ];

  # NFS mount for Dawarich data — removed idle-timeout/noauto
  # so it stays mounted
  fileSystems."/mnt/dawarich-data" = {
    device = "192.168.178.128:/srv/nfs/shared/dawarich";
    fsType = "nfs";
    options = [
      "nfsvers=3"
      "soft"
    ];
  };

  # --- PostgreSQL with PostGIS ---
  services.postgresql = {
    enable = true;
    package = pkgs.postgresql_17;
    dataDir = "/mnt/dawarich-data/postgresql";
    extensions = ps: [ ps.postgis ];
    authentication = ''
      # Allow local connections without password (unix socket)
      local all all trust
      # Allow Docker containers on the host to connect
      host all all 127.0.0.1/32 md5
      host all all 172.16.0.0/12 md5
    '';
    settings = {
      listen_addresses = lib.mkForce "*";
    };
    initialScript = "/mnt/dawarich-data/pg-init.sql";
  };

  # --- Redis ---
  services.redis.servers.dawarich = {
    enable = true;
    port = 6379;
    bind = "127.0.0.1 172.17.0.1";
    settings = {
      dir = lib.mkForce "/mnt/dawarich-data/redis";
      save = [ "900 1" "300 10" ];
      protected-mode = "no";
      stop-writes-on-bgsave-error = "no";
    };
  };

  # Ensure NFS data directories exist before services start
  systemd.tmpfiles.rules = [
    "d /mnt/dawarich-data/postgresql 0700 postgres postgres -"
    "d /mnt/dawarich-data/redis 0700 redis redis -"
    "d /mnt/dawarich-data/storage 0755 root root -"
    "d /mnt/dawarich-data/watched 0755 root root -"
    "d /mnt/dawarich-data/public 0755 root root -"
  ];

  # Make sure PostgreSQL and Redis wait for the NFS mount
  systemd.services.postgresql.after = [ "mnt-dawarich\\x2ddata.mount" ];
  systemd.services.postgresql.requires = [ "mnt-dawarich\\x2ddata.mount" ];
  systemd.services."redis-dawarich".after = [ "mnt-dawarich\\x2ddata.mount" ];
  systemd.services."redis-dawarich".requires = [ "mnt-dawarich\\x2ddata.mount" ];
  systemd.services."redis-dawarich".serviceConfig.ReadWritePaths = [ "/mnt/dawarich-data/redis" ];

  # --- Docker for Dawarich app containers ---
  virtualisation.docker.enable = true;

  virtualisation.oci-containers = {
    backend = "docker";
    containers = {
      dawarich_app = {
        image = dawarichImage;
        ports = [ "3000:3000" ];
        volumes = dawarichVolumes;
        environmentFiles = [ "/mnt/dawarich-data/dawarich.env" ];
        environment = {
          RAILS_ENV = "production";
          REDIS_URL = "redis://host.docker.internal:6379/0";
          DATABASE_HOST = "host.docker.internal";
          DATABASE_PORT = "5432";
          DATABASE_NAME = "dawarich_production";
          APPLICATION_HOSTS = "localhost,192.168.178.62,dawarich01,dawarich.motzfix.com";
          APPLICATION_PROTOCOL = "http";
          TIME_ZONE = "Europe/Berlin";
          RAILS_LOG_TO_STDOUT = "true";
          SELF_HOSTED = "true";
          STORE_GEODATA = "true";
        } // oidcEnv;
        extraOptions = [
          "--add-host=host.docker.internal:host-gateway"
          "--memory=4g"
          "--cpus=0.5"
        ];
        cmd = [
          "bin/rails" "server"
          "-p" "3000"
          "-b" "0.0.0.0"
        ];
        dependsOn = [];
      };

      dawarich_sidekiq = {
        image = dawarichImage;
        volumes = dawarichVolumes;
        environmentFiles = [ "/mnt/dawarich-data/dawarich.env" ];
        environment = {
          RAILS_ENV = "production";
          REDIS_URL = "redis://host.docker.internal:6379/0";
          DATABASE_HOST = "host.docker.internal";
          DATABASE_PORT = "5432";
          DATABASE_NAME = "dawarich_production";
          APPLICATION_HOSTS = "localhost,192.168.178.62,dawarich01,dawarich.motzfix.com";
          APPLICATION_PROTOCOL = "http";
          TIME_ZONE = "Europe/Berlin";
          RAILS_LOG_TO_STDOUT = "true";
          SELF_HOSTED = "true";
          STORE_GEODATA = "true";
          BACKGROUND_PROCESSING_CONCURRENCY = "10";
        } // oidcEnv;
        extraOptions = [
          "--add-host=host.docker.internal:host-gateway"
        ];
        cmd = [
          "bundle" "exec"
          "sidekiq"
        ];
        dependsOn = [ "dawarich_app" ];
      };
    };
  };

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

  # Open ports: 3000 (Dawarich UI)
  networking.firewall.allowedTCPPorts = [ 3000 ];

  # Allow Docker containers to reach PostgreSQL and Redis on the host
  networking.firewall.interfaces."docker0".allowedTCPPorts = [ 5432 6379 ];

  system.stateVersion = "25.11";
}
