{lib}: let
  secretReadCmds = ["cat" "head" "tail" "less" "more" "bat" "rg" "grep"];
  secretGlobs = [
    "*.env*"
    "*secrets/*"
    "*.ssh/*"
    "*.gnupg/*"
    "*.aws/*"
    "*.docker/*"
    "*.kube/*"
    "*.direnv/*"
    "*.devenv/*"
    "*.git/config*"
  ];
  secretBashDenies = lib.listToAttrs (lib.concatMap
    (cmd:
      map (glob: {
        name = "${cmd} ${glob}";
        value = "deny";
      })
      secretGlobs)
    secretReadCmds);
in {
  default_agent = "plan";
  share = "disabled";

  formatter = {
    alejandra = {
      command = [
        "alejandra"
        "$FILE"
      ];
      extensions = [".nix"];
    };
  };

  watcher.ignore = [
    ".direnv"
    ".devenv"
    ".env"
    "*.env"
    "*.env.*"
    "secrets"
    ".ssh"
    ".gnupg"
    ".aws"
    ".docker"
    ".kube"
    ".git"
    "node_modules"
    "dist"
    "build"
    "target"
    ".cache"
  ];

  permission = {
    # Paths are relative inside the project and absolute outside it, so the
    # leading "*" makes these match at any depth and outside the project.
    read = {
      "*" = "allow";
      "*.env" = "deny";
      "*.env.*" = "deny";
      "*.env.example" = "allow";
      "*secrets/*" = "deny";
      "*.ssh/*" = "deny";
      "*.gnupg/*" = "deny";
      "*.aws/*" = "deny";
      "*.docker/*" = "deny";
      "*.kube/*" = "deny";
      "*.direnv/*" = "deny";
      "*.devenv/*" = "deny";
      "*.git/config" = "deny";
      ".config/*" = "ask";
    };

    list = "allow";
    glob = "allow";
    grep = "allow";

    webfetch = "allow";

    skill = {
      "*" = "allow";
    };

    external_directory = "ask";

    bash =
      {
        "*" = "ask";
        "cd *" = "allow";
        "ls*" = "allow";
        "pwd" = "allow";
        "rg *" = "allow";
        "cat *" = "allow";
        "head *" = "allow";
        "tail *" = "allow";
        "wc *" = "allow";
        "which *" = "allow";

        # find/fd can run or delete things, so those forms still ask.
        "find *" = "allow";
        "find *-exec*" = "ask";
        "find *-ok*" = "ask";
        "find *-delete*" = "ask";
        "find *-fprint*" = "ask";
        "find *-fls*" = "ask";
        "fd *" = "allow";
        "fd *-x*" = "ask";
        "fd *-X*" = "ask";
        "fd *--exec*" = "ask";

        "git status*" = "allow";
        "git diff*" = "allow";
        "git log*" = "allow";
        "git add*" = "allow";
        "git fetch*" = "allow";
        "git show*" = "allow";
        "git blame*" = "allow";
        "git rev-parse*" = "allow";
        "git remote -v" = "allow";
        "git stash list*" = "allow";

        # "git branch **" asks for any argument but (unlike "git branch *")
        # doesn't match bare "git branch", and sorts before the "-..." allows.
        "git branch" = "allow";
        "git branch **" = "ask";
        "git branch --show-current" = "allow";
        "git branch --list*" = "allow";
        "git branch -a" = "allow";
        "git branch -r" = "allow";
        "git branch -v" = "allow";
        "git branch -vv" = "allow";
        "git branch --all" = "allow";
        "git branch --remotes" = "allow";
        "git tag" = "allow";
        "git tag **" = "ask";
        "git tag -l*" = "allow";
        "git tag --list*" = "allow";

        "nix flake check*" = "allow";
        "nix eval *" = "allow";
        "nix build *" = "allow";
        "nix fmt*" = "allow";
        "alejandra *" = "allow";

        "sudo*" = "deny";
        "doas*" = "deny";

        "nixx*" = "deny";
        "home-manager*" = "ask";
        "nixos-rebuild*" = "ask";

        "git commit*" = "ask";
        # "git push *" (not "git push*") so the force-push denies sort after it.
        "git push *" = "ask";
        "git push -f*" = "deny";
        "git push --force*" = "deny";
        "git push * -f*" = "deny";
        "git push * --force*" = "deny";
        "git push *+*" = "deny";
        "git pull*" = "ask";
        "git clone*" = "ask";
        "git restore*" = "ask";
        "git reset*" = "ask";
        "git revert*" = "ask";
        "git cherry-pick*" = "ask";
        "git rebase*" = "ask";
        "git merge*" = "ask";
        "git checkout*" = "ask";
        "git switch*" = "ask";
      }
      // secretBashDenies;
  };
}
