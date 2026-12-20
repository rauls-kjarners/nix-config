param(
    [Parameter(Mandatory)][string]$Dotfiles,
    [Parameter(Mandatory)][string]$Windows
)

$ErrorActionPreference = 'Stop'

function New-ConfigLink([string]$Path, [string]$Target) {
    New-Item -ItemType SymbolicLink -Force -Path $Path -Target $Target | Out-Null
}

New-ConfigLink (Join-Path $env:USERPROFILE '.wezterm.lua') (Join-Path $Dotfiles 'home\private_dot_config\wezterm\wezterm.lua')
New-ConfigLink (Join-Path $env:USERPROFILE '.tridactyl\tridactyl.json') (Join-Path $Windows 'tridactyl.json')

Write-Host 'Symlinks created. Press any key to close...'
$null = $Host.UI.RawUI.ReadKey('NoEcho,IncludeKeyDown')
