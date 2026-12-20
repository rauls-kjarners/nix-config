# Sourced from programs.fish.interactiveShellInit; environment lives in home.sessionVariables.

# Inherited copies of switch_theme's universal variables become globals and would shadow later switches.
set -e -g BAT_THEME DELTA_FEATURES FZF_DEFAULT_OPTS GLAMOUR_STYLE

# New shells match the Windows appearance; already open shells switch with the dark and light aliases.
set -l _desired_theme light
set -l _os_theme (powershell.exe -NoProfile -Command "Get-ItemPropertyValue -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize' -Name 'AppsUseLightTheme'" 2>/dev/null | tr -d '\r\n')
if test "$_os_theme" = 0
    set _desired_theme dark
end
switch_theme "$_desired_theme"

# Untracked, machine-local settings.
if test -f ~/.config/fish/local.fish
    source ~/.config/fish/local.fish
end
