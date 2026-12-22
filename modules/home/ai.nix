# ╭──────────────────────────────────────────────────────────╮
# │ AI                                                       │
# ╰──────────────────────────────────────────────────────────╯
{
  flake,
  lib,
  pkgs,
  ...
}:
let
  inherit (flake) inputs;
  inherit (inputs) self;
  llmPkgs = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system};

  skillSources = {
    # Matt Pocock's skills are grouped in category folders (e.g.
    # `engineering/implement`). Codex discovers nested skills recursively, but
    # Claude Code only reads `skills/<name>/SKILL.md`, so flatten via `rename`.
    matt-pocock-skills = {
      path = inputs.matt-pocock-skills;
      subdir = "skills";
    };
    # Addy's skills reference shared files in `references/` at the repo root.
    addy-agent-skills = {
      path = inputs.addy-agent-skills;
      filter.nameRegex = "^skills/.*$";
    };
    # Emil's skills are flat under skills/; rename `prototype` to avoid
    # colliding with Matt Pocock's flattened `prototype` skill.
    emil-skills = {
      path = inputs.emil-skills;
      subdir = "skills";
    };
    humanizer.path = inputs.humanizer;
    taste-skill = {
      path = inputs.taste-skill;
      subdir = "skills";
    };
  };

  discover =
    name:
    inputs.agent-skills.lib.agent-skills.discoverCatalog {
      ${name} = skillSources.${name};
    };

  flattenSource =
    name:
    lib.mapAttrs' (
      id: entry:
      let
        flat = baseNameOf id;
      in
      lib.nameValuePair flat {
        from = name;
        path = entry.relPath;
        rename = flat;
      }
    ) (discover name);

  emilCatalog = discover "emil-skills";
  emilSkillsToEnable = builtins.filter (id: id != "prototype") (builtins.attrNames emilCatalog);
  emilPrototypeExplicit = {
    emil-prototype = {
      from = "emil-skills";
      path = emilCatalog.prototype.relPath;
      rename = "emil-prototype";
    };
  };

  aixCodePackage = inputs.aix-code.packages.${pkgs.stdenv.hostPlatform.system}.t3code-full.override {
    enableOpencode = true;
    enableGitLab = true;
    extraRuntimePackages = [ pkgs.antigravity-acp ];
  };
in
{
  imports = [
    inputs.agent-skills.homeManagerModules.default
    inputs.agent-playbook.homeManagerModules.default

    self.homeModules.opencode
  ];
  home.sessionVariables.AGY_CLI_DISABLE_AUTO_UPDATE = "1";
  programs = {
    claude-code = {
      enable = true;
      package = llmPkgs.claude-code;
      mutableSettings = true;
      settings = {
        attribution = {
          commit = "";
          pr = "";
        };
        autoMemoryEnabled = false;
        syncClaudeAiPlugins = false;
        env = {
          DISABLE_AUTOUPDATER = "1";
          CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC = "1";
          DISABLE_FEEDBACK_COMMAND = "1";
          CLAUDE_CODE_DISABLE_FEEDBACK_SURVEY = "1";
          ENABLE_PROMPT_CACHING_1H = "1";
        };
      };
    };
    codex = {
      enable = true;
      package = llmPkgs.codex;
      mutableSettings = true;
      settings = {
        check_for_update_on_startup = false;
        web_search = "live";
        personality = "none";
        analytics.enabled = false;
        feedback.enabled = false;
        otel = {
          exporter = "none";
          trace_exporter = "none";
          metrics_exporter = "none";
        };
        features = {
          memories = false;
          remote_plugin = false;
          skill_mcp_dependency_install = false;
        };
        memories = {
          generate_memories = false;
          use_memories = false;
        };
      };
    };
    antigravity-cli = {
      enable = true;
      package = llmPkgs.antigravity-cli;
      mutableSettings = true;
      settings = {
        showFeedbackSurvey = false;
      };
    };
    agent-playbook = {
      enable = true;
      skills.agentSkills.enable = true;
      # ~/.codex/hooks.json existed unmanaged and empty before.
      hooks.codex.force = true;
      policy = import ./ai-hooks/playbook-policy.nix;
    };
    agent-skills = {
      enable = true;
      sources = skillSources;
      skills = {
        enableAll = [
          "humanizer"
          "taste-skill"
        ];
        enable = emilSkillsToEnable;
        explicit =
          flattenSource "matt-pocock-skills" // flattenSource "addy-agent-skills" // emilPrototypeExplicit;
      };
      targets.agents.enable = true;
      targets.claude.enable = true;
      targets.codex.enable = true;
      targets.opencode.enable = true;
    };
    t3code = {
      enable = true;
      package = aixCodePackage;
    };
  };
}
