{config, ...}: {
  imports = [
    ./hardware-config.nix

    ../../system/boot.nix
    ../../system/docker.nix
    ../../system/home-manager.nix
    ../../system/nix.nix
    ../../system/user.nix
    ../../system/util.nix
    ../../system/virtualization.nix

    ../../system/services/openssh.nix
    ../../system/services/tailscale.nix
  ];

  users.users.${config.var.username}.linger = true;

  system.stateVersion = "25.05";
}
