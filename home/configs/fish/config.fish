# Sourced from programs.fish.interactiveShellInit; environment lives in home.sessionVariables.

# Fallback until switch_theme sets the universal BAT_THEME.
if test "$_switch_theme_active" = light
    set -gx BAT_THEME gruvbox-light
else
    set -gx BAT_THEME gruvbox-dark
end

# New shells match the OS appearance; dark-notify (macOS) switches already open shells.
set -l _desired_theme light
if test (uname) = Darwin
    if defaults read -g AppleInterfaceStyle >/dev/null 2>&1
        set _desired_theme dark
    end
else if type -q gdbus
    # Freedesktop color-scheme: 1 = dark, 2 = light, 0 = no preference.
    set -l _os_theme (gdbus call --session --dest=org.freedesktop.portal.Desktop --object-path=/org/freedesktop/portal/desktop --method=org.freedesktop.portal.Settings.Read org.freedesktop.appearance color-scheme 2>/dev/null | awk -F'uint32 ' '{print $2}' | tr -d '>,)')
    if test "$_os_theme" = 1
        set _desired_theme dark
    end
else if type -q powershell.exe
    set -l _os_theme (powershell.exe -NoProfile -Command "Get-ItemPropertyValue -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize' -Name 'AppsUseLightTheme'" 2>/dev/null | tr -d '\r\n')
    if test "$_os_theme" = 0
        set _desired_theme dark
    end
end
switch_theme "$_desired_theme"

# Untracked, machine-local settings.
if test -f ~/.config/fish/local.fish
    source ~/.config/fish/local.fish
end
