{pkgs}: let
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
  secretBashDenies =
    pkgs.lib.concatMap
    (cmd: map (glob: "Bash(${cmd} ${glob})") secretGlobs)
    secretReadCmds;
in {
  includeCoAuthoredBy = false;

  permissions = {
    allow = [
      "Bash(cd:*)"
      "Bash(ls:*)"
      "Bash(pwd)"
      "Bash(rg:*)"
      "Bash(cat:*)"
      "Bash(head:*)"
      "Bash(tail:*)"
      "Bash(wc:*)"
      "Bash(find:*)"
      "Bash(fd:*)"
      "Bash(which:*)"

      "Bash(git status:*)"
      "Bash(git diff:*)"
      "Bash(git log:*)"
      "Bash(git add:*)"
      "Bash(git fetch:*)"
      "Bash(git show:*)"
      "Bash(git blame:*)"
      "Bash(git rev-parse:*)"
      "Bash(git remote -v)"
      "Bash(git stash list:*)"

      "Bash(git branch)"
      "Bash(git branch --show-current)"
      "Bash(git branch --list:*)"
      "Bash(git branch -a)"
      "Bash(git branch -r)"
      "Bash(git branch -v)"
      "Bash(git branch -vv)"
      "Bash(git branch --all)"
      "Bash(git branch --remotes)"
      "Bash(git tag)"
      "Bash(git tag -l:*)"
      "Bash(git tag --list:*)"

      "Bash(nix flake check:*)"
      "Bash(nix eval:*)"
      "Bash(nix build:*)"
      "Bash(nix fmt:*)"
      "Bash(alejandra:*)"

      "WebFetch"
      "WebSearch"
    ];

    ask = [
      "Read(./**/.config/**)"

      "Bash(find *-exec*)"
      "Bash(find *-ok*)"
      "Bash(find *-delete*)"
      "Bash(find *-fprint*)"
      "Bash(find *-fls*)"
      "Bash(fd *-x*)"
      "Bash(fd *-X*)"
      "Bash(fd *--exec*)"

      "Bash(home-manager:*)"
      "Bash(nixos-rebuild:*)"

      "Bash(git commit:*)"
      "Bash(git push:*)"
      "Bash(git pull:*)"
      "Bash(git clone:*)"
      "Bash(git restore:*)"
      "Bash(git reset:*)"
      "Bash(git revert:*)"
      "Bash(git cherry-pick:*)"
      "Bash(git rebase:*)"
      "Bash(git merge:*)"
      "Bash(git checkout:*)"
      "Bash(git switch:*)"
    ];

    deny =
      [
        "Read(./.env)"
        "Read(./.env.*)"
        "Read(./**/.env)"
        "Read(./**/.env.*)"
        "Read(./**/*.env)"
        "Read(./**/secrets/**)"
        "Read(./**/.direnv/**)"
        "Read(./**/.devenv/**)"
        "Read(./**/.git/config)"

        "Read(~/.ssh/**)"
        "Read(~/.gnupg/**)"
        "Read(~/.aws/**)"
        "Read(~/.docker/**)"
        "Read(~/.kube/**)"

        "Bash(sudo:*)"
        "Bash(doas:*)"

        "Bash(nixx:*)"

        "Bash(git push -f:*)"
        "Bash(git push --force:*)"
        "Bash(git push * -f*)"
        "Bash(git push * --force*)"
        "Bash(git push *+*)"
      ]
      ++ secretBashDenies;
  };

  hooks.PostToolUse = [
    {
      matcher = "Edit|MultiEdit|Write";
      hooks = [
        {
          type = "command";
          command = ''
            file="$(${pkgs.jq}/bin/jq -r '.tool_input.file_path // empty')"
            case "$file" in
              *.nix)
                if [ -f "$file" ]; then
                  ${pkgs.alejandra}/bin/alejandra --quiet "$file" || true
                fi
                ;;
            esac
          '';
        }
      ];
    }
  ];
}
