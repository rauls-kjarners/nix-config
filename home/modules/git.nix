{ pkgs, user, ... }:

{
  programs.git = {
    enable = true;
    lfs.enable = true;

    settings = {
      user.name = user.fullName;
      user.email = user.email;
      core.editor = "nvim";
      init.defaultBranch = "main";
      pull.rebase = true;
      merge.conflictStyle = "zdiff3";
    };

    ignores = [
      ".phpactor.json"
      ".DS_Store"
      ".DS_Store?"
      "._*"
      ".Spotlight-V100"
      ".Trashes"
      "ehthumbs.db"
      "Thumbs.db"
      "**/.claude/settings.local.json"
    ];
  };

  programs.gh = {
    enable = true;
    extensions = [ pkgs.gh-dash ];
  };

  # switch_theme selects one of these features.
  programs.delta = {
    enable = true;
    enableGitIntegration = true;
    options = {
      navigate = true;
      hyperlinks = true;
      hyperlinks-file-link-format = "file://{path}:{line}";
      line-numbers = true;

      gruvbox-material-dark = {
        syntax-theme = "gruvbox-dark";
        commit-style = "#d8a657 bold";
        commit-decoration-style = "#504945 box";
        file-style = "#ebdbb2 bold";
        file-decoration-style = "#d8a657 ul";
        hunk-header-file-style = "#7daea3";
        hunk-header-line-number-style = "#d8a657";
        hunk-header-decoration-style = "#504945 box";
        minus-style = "syntax #3c1f1e";
        minus-non-emph-style = "syntax #3c1f1e";
        minus-emph-style = "syntax #4c2f2e";
        minus-empty-line-marker-style = "syntax #3c1f1e";
        line-numbers-minus-style = "#ea6962";
        plus-style = "syntax #283b31";
        plus-non-emph-style = "syntax #283b31";
        plus-emph-style = "syntax #384b41";
        plus-empty-line-marker-style = "syntax #283b31";
        line-numbers-plus-style = "#a9b665";
        line-numbers-zero-style = "#504945";
      };

      gruvbox-material-light = {
        syntax-theme = "gruvbox-light";
        commit-style = "#b47109 bold";
        commit-decoration-style = "#ebdbb2 box";
        file-style = "#3c3836 bold";
        file-decoration-style = "#b47109 ul";
        hunk-header-decoration-style = "#ebdbb2 box";
        hunk-header-file-style = "#45707a";
        hunk-header-line-number-style = "#b47109";
        minus-style = "syntax #f0c6c6";
        minus-non-emph-style = "syntax #f0c6c6";
        minus-emph-style = "syntax #eeb6b6";
        minus-empty-line-marker-style = "syntax #f0c6c6";
        line-numbers-minus-style = "#c14a4a";
        plus-style = "syntax #d8e5cd";
        plus-non-emph-style = "syntax #d8e5cd";
        plus-emph-style = "syntax #c8d5bd";
        plus-empty-line-marker-style = "syntax #d8e5cd";
        line-numbers-plus-style = "#6c782e";
        line-numbers-zero-style = "#ebdbb2";
      };
    };
  };
}
