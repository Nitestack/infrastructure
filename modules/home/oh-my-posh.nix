# ╭──────────────────────────────────────────────────────────╮
# │ Oh My Posh                                               │
# ╰──────────────────────────────────────────────────────────╯
let
  seg =
    type: attrs:
    {
      inherit type;
      style = "plain";
      background = "transparent";
    }
    // attrs;
in
{
  programs.oh-my-posh = {
    enable = true;
    settings = {
      final_space = true;
      upgrade_notice = false;
      version = 2;
      console_title_template = "{{ if .WSL }}WSL: {{ end }}{{ .Shell }} in {{ .Folder }}";
      blocks = [
        {
          type = "prompt";
          alignment = "left";
          newline = true;
          segments = [
            (seg "os" {
              foreground_templates = [
                "{{ if eq .OS \"nixos\" }}#5277C3{{ end }}"
                "{{ if eq .OS \"raspbian\" }}#C51D4A{{ end }}"
              ];
              template = "{{ .Icon }} ";
            })
            (seg "path" {
              foreground = "blue";
              template = "{{ .Path }}";
              properties = {
                folder_separator_icon = "/";
                style = "full";
              };
            })
            (seg "session" {
              foreground = "yellow";
              template = "{{ if .SSHSession }} (SSH){{ end }}";
            })
            (seg "nix-shell" {
              foreground = "blue";
              template = "{{ if ne .Type \"unknown\" }} (Nix Shell){{ end }}";
            })
            (seg "git" {
              foreground = "green";
              foreground_templates = [
                "{{ if or (.Working.Changed) (.Staging.Changed) }}yellow{{ end }}"
                "{{ if and (gt .Ahead 0) (gt .Behind 0) }}red{{ end }}"
                "{{ if gt .Ahead 0 }}magenta{{ end }}"
                "{{ if gt .Behind 0 }}magenta{{ end }}"
              ];
              properties = {
                fetch_status = true;
                fetch_upstream_icon = true;
              };
            })
          ];
        }
        {
          type = "rprompt";
          overflow = "hidden";
          segments = [
            (seg "executiontime" {
              foreground = "green";
              foreground_templates = [ "{{ if gt .Code 0 }}red{{ end }}" ];
              properties.threshold = 5000;
            })
          ];
        }
        {
          type = "prompt";
          alignment = "left";
          newline = true;
          segments = [
            (seg "text" {
              foreground_templates = [
                "{{ if or .Root (gt .Code 0) }}red{{ end }}"
                "{{ if eq .Code 0 }}magenta{{ end }}"
              ];
              template = "{{ if .Root }}{{ else }}{{ end }}";
            })
          ];
        }
      ];
      transient_prompt = {
        foreground_templates = [
          "{{ if gt .Code 0 }}red{{ end }}"
          "{{ if eq .Code 0 }}magenta{{ end }}"
        ];
        background = "transparent";
        template = "❯ ";
      };
      secondary_prompt = {
        foreground = "magenta";
        background = "transparent";
        template = "❯❯ ";
      };
    };
  };
}
