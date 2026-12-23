# Shared config for all VMs.
{ ... }:
{
  programs.bash.interactiveShellInit = ''
    bind '"\e[5~": history-search-backward'
    bind '"\e[6~": history-search-forward'
  '';

  # as i give vms small disks i have to make them run the garbage collector more automatically
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };
  nix.settings.auto-optimise-store = true;

  # so my wheel users can also push the system config to the vms using "[...] --target-host user@host --sudo --ask-sudo-password"
  # "deploy" user for nix copy.
  nix.settings.trusted-users = [ "root" "@wheel" "deploy" ];

  # Key only, and only from git01's LAN IP. 
  users.users.deploy = {
    isNormalUser = true;
    description = "Forgejo CI deploys";
    openssh.authorizedKeys.keys = [
      ''from="192.168.178.71" ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIK8AjyZwHAx4cCU9/wZ2aVe9w40ntRk51AzCqeyBFsqt forgejo-ci-vms@git01''
    ];
  };
  security.sudo.extraRules = [
    {
      users = [ "deploy" ];
      commands = [ { command = "ALL"; options = [ "NOPASSWD" ]; } ];
    }
  ];
}
