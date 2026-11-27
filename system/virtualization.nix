{
  config,
  pkgs,
  ...
}: let
  username = config.var.username;
in {
  virtualisation.libvirtd = {
    enable = true;
    qemu = {
      package = pkgs.qemu_kvm;
      swtpm.enable = true;
      vhostUserPackages = [pkgs.virtiofsd];
    };
  };

  users.users.${username}.extraGroups = ["libvirtd" "kvm"];
}
