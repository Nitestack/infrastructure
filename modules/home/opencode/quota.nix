# opencode-quota v6 settings (opencode-quota/settings.jsonc). Nested keys
# follow the plugin's schema; unset keys keep their upstream defaults.
{
  version = 6;
  # v6 lists disabled providers; keep every built-in one off except OpenAI.
  providers.off = [
    "alibaba-coding-plan"
    "alibaba-token-plan"
    "anthropic"
    "anthropic-api"
    "commandcode"
    "copilot"
    "cursor"
    "custom"
    "deepseek"
    "google-agy"
    "google-gemini-cli"
    "kimi-code-plan-cn"
    "kimi-code-plan-global"
    "minimax-china-coding-plan"
    "minimax-coding-plan"
    "ollama-cloud"
    "opencode"
    "opencode-go"
    "openrouter"
    "xai"
    "xiaomi"
    "zai"
    "zhipu"
  ];
  toast = {
    show = false;
    sessionTokens = false;
  };
  sidebar.sessionTokens = false;
}
