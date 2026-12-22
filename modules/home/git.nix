# ╭──────────────────────────────────────────────────────────╮
# │ Git                                                      │
# ╰──────────────────────────────────────────────────────────╯
{
  lib,
  meta,
  ...
}:
let
  inherit (meta) git;
in
{
  programs = {
    gh = {
      enable = true;
      settings.git_protocol = "ssh";
    };
    git = {
      enable = true;
      settings = {
        alias.count-lines = "! git log --author=\"$1\" --pretty=tformat: --numstat | awk '{ add += $1; subs += $2; loc += $1 - $2 } END { printf \"added lines: %s, removed lines: %s, total lines: %s\\n\", add, subs, loc }' #";
        user = {
          name = git.userName;
          email = git.userEmail;
        };
        core = {
          editor = "nvim";
          longpaths = true;
        };
        pull.rebase = true;
        merge = {
          autoStash = true;
          conflictstyle = "zdiff3";
        };
        rebase.autoStash = true;
        push.autoSetupRemote = true;
        init.defaultBranch = "main";
      };
      signing = {
        key = lib.mkDefault git.userEmail;
        format = lib.mkDefault "openpgp";
        signByDefault = true;
      };
    };
    delta = {
      enable = true;
      enableGitIntegration = true;
      options = {
        dark = meta.catppuccin.flavor != "latte";
        line-numbers = true;
        navigate = true;
        side-by-side = true;
      };
    };
    ssh = {
      enable = true;
      enableDefaultConfig = false;
      settings = {
        "git.nhanph.am" = lib.hm.dag.entryBefore [ "*" ] {
          User = "git";
          Port = 2222;
        };
        "*".AddKeysToAgent = "yes";
      };
    };
  };
}
