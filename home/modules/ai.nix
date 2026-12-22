{ mkConfigLink, pkgs, ... }:

{
  programs.claude-code = {
    enable = true;
    mcpServers = {
      nixos.command = "${pkgs.mcp-nixos}/bin/mcp-nixos";
      playwright = {
        command = "${pkgs.playwright-mcp}/bin/playwright-mcp";
        args = [ "--headless" ];
      };
    };
  };
  programs.antigravity-cli.enable = true;

  # Out-of-store links, so edits made inside the agents land in the dotfiles repo.
  home.file = {
    ".claude/CLAUDE.md".source = mkConfigLink "private_dot_claude/CLAUDE.md";
    ".claude/settings.json".source = mkConfigLink "private_dot_claude/settings.json";
    ".claude/statusline.sh".source = mkConfigLink "private_dot_claude/statusline.sh";
    # Link the file, not the directory: herdr installs its own hook into ~/.claude/hooks.
    ".claude/hooks/git-rule.sh".source = mkConfigLink "private_dot_claude/hooks/git-rule.sh";
    ".claude/skills/code-review-loop".source =
      mkConfigLink "private_dot_claude/skills/code-review-loop";
    ".gemini/config/AGENTS.md".source = mkConfigLink "dot_gemini/config/AGENTS.md";
  };
}
