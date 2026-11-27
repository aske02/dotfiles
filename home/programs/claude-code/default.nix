{
  config,
  lib,
  pkgs,
  inputs,
  ...
}: let
  cfg = config.dot.programs.claude-code;
in {
  options.dot.programs.claude-code = {
    extraSettings = lib.mkOption {
      type = lib.types.attrs;
      default = {};
      description = "Extra Claude Code settings merged into defaults";
    };

    skills = lib.mkOption {
      type = lib.types.attrsOf (lib.types.either lib.types.lines lib.types.path);
      default = {
        dependency-audit = ../opencode/skills/dependency-audit;
        skill-creator = "${inputs.skills-catalog.anthropic}/skill-creator";
        react-best-practices = "${inputs.skills-catalog.vercel}/react-best-practices";
        web-design-guidelines = "${inputs.skills-catalog.vercel}/web-design-guidelines";
      };
      description = "Skills installed into Claude Code's skills directory";
    };
  };

  config = {
    programs.claude-code = {
      enable = true;
      package = pkgs.claude-code;
      settings = lib.recursiveUpdate (import ./settings.nix {inherit pkgs;}) cfg.extraSettings;
      skills = cfg.skills;
    };
  };
}
