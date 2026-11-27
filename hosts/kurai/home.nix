{
  config,
  lib,
  ...
}: let
  profile = config.home.profileDirectory;
in {
  imports = [
    ../../home/shell

    ../../home/programs/claude-code
    ../../home/programs/opencode
    ../../home/programs/t3code.nix
    ../../home/programs/git.nix
    ../../home/programs/ssh.nix
    ../../home/programs/tailscale.nix

    ../../home/scripts/nixx.nix
  ];

  home = {
    inherit (config.var) username;
    homeDirectory = "/home/${config.var.username}";

    stateVersion = "25.05";
  };

  programs.home-manager.enable = true;

  programs.git.settings.core.editor = lib.mkForce "vim";

  programs.git.settings.commit.gpgSign = lib.mkForce false;

  dot.programs.opencode = {
    addons.plannotator.enable = false;
    addons.notifier.sound = false;
    addons.notifier.notification = false;
  };

  systemd.user.services.t3code = {
    Unit = {
      Description = "T3 Code server";
      After = ["network-online.target"];
      Wants = ["network-online.target"];
    };

    Service = {
      ExecStart = "${profile}/bin/t3 serve --lan";
      Environment = [
        "PATH=${profile}/bin:/run/current-system/sw/bin"
      ];
      WorkingDirectory = "%h";
      Restart = "on-failure";
      RestartSec = 5;
    };

    Install.WantedBy = ["default.target"];
  };
}
