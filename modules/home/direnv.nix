# ╭──────────────────────────────────────────────────────────╮
# │ direnv                                                   │
# ╰──────────────────────────────────────────────────────────╯
{
  programs.direnv = {
    enable = true;
    # Make direnv messages less verbose
    config.global.hide_env_diff = true;
  };
}
