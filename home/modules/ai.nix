{ mkConfigLink, pkgs, ... }:

{
  programs.claude-code = {
    enable = true;
    mcpServers.playwright = {
      command = "${pkgs.playwright-mcp}/bin/playwright-mcp";
      args = [ "--headless" ];
    };
  };
  programs.antigravity-cli.enable = true;

  # Out-of-store links, so edits made inside the agents land in this repo.
  home.file = {
    ".claude/CLAUDE.md".source = mkConfigLink "claude/CLAUDE.md";
    ".claude/settings.json".source = mkConfigLink "claude/settings.json";
    ".claude/statusline.sh".source = mkConfigLink "claude/statusline.sh";
    # Link the file, not the directory: herdr installs its own hook into ~/.claude/hooks.
    ".claude/hooks/git-rule.sh".source = mkConfigLink "claude/hooks/git-rule.sh";
    ".gemini/config/AGENTS.md".source = mkConfigLink "antigravity/AGENTS.md";
  };
}
