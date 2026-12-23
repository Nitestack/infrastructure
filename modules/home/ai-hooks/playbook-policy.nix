let
  codex-profile = "codex";
in
{
  allow = [
    # Implementation, research and tests: Haiku 5.5 High.
    {
      role = "implementation";
      provider = "claudeAgent";
      model = "claude-haiku-5-5";
      effort = [ "high" ];
      class = "standard";
    }
    {
      role = "research";
      provider = "claudeAgent";
      model = "claude-haiku-5-5";
      effort = [ "high" ];
    }
    {
      role = "test";
      provider = "claudeAgent";
      model = "claude-haiku-5-5";
      effort = [ "high" ];
    }
    # Top-level t3_thread_launch probes (e.g. Loom reviewer launches): Haiku 5.5 without effort.
    {
      role = "default";
      provider = "claudeAgent";
      model = "claude-haiku-5-5";
    }

    # Hard tickets (persistence, crash/retry, concurrency, security, install
    # and update): Opus 5.6 Medium. class = "hard" tells the orchestrator this
    # is the hard-ticket implementer (owner rule, 2026-12-05).
    {
      role = "implementation";
      provider = "claudeAgent";
      model = "claude-opus-5-6";
      effort = [ "medium" ];
      class = "hard";
    }
    # Architecture planning / read-only research & hard tests: Opus 5.6 Medium (owner rule, 2026-12-08).
    {
      role = "research";
      provider = "claudeAgent";
      model = "claude-opus-5-6";
      effort = [ "medium" ];
    }
    {
      role = "test";
      provider = "claudeAgent";
      model = "claude-opus-5-6";
      effort = [ "medium" ];
    }

    # Codex models (GPT-6.2 Sol, GPT-6.3 Astra) only review and sit on councils; they never
    # implement (owner rule, 2026-12-05).

    # Reviews: GPT-6.2 Sol Low
    {
      role = "review";
      provider = codex-profile;
      model = "gpt-6.2-sol";
      effort = [ "low" ];
      class = "standard";
    }

    # Council seats and hard-ticket reviews: GPT-6.3 Astra Medium (owner rule,
    # 2026-12-23), Opus 5.6 Medium and Gemini 4 Neon Medium on Antigravity.
    # At most one Opus at a time is a skill rule; the guard does not count.
    {
      role = "review";
      provider = codex-profile;
      model = "gpt-6.3-astra";
      effort = [ "medium" ];
      class = "hard";
    }
    {
      role = "review";
      provider = "claudeAgent";
      model = "claude-opus-5-6";
      effort = [ "medium" ];
      class = "hard";
    }
    {
      role = "review";
      provider = "antigravity";
      model = "gemini-4-neon";
      effort = [ "medium" ];
      class = "hard";
    }

    # Claude subagents (Agent tool): Haiku only.
    { model = "haiku"; }

    # Spawns without their own model choice inherit the caller's model: Claude
    # subagents without a model (Explore, general-purpose, ...), schedule_task,
    # t3_thread_launch and delegate_task without a target, Workflow. Needed for
    # subagents and the automation. Under an Opus caller this means Opus.
    { model = "inherit"; }
  ];
  deny.global = [ ];
}
