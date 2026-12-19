param([Parameter(Mandatory)][string]$Configs)

$ErrorActionPreference = 'Stop'
$tridactyl = Join-Path $env:USERPROFILE '.tridactyl'
$themes = Join-Path $tridactyl 'themes'

function New-ConfigLink([string]$Path, [string]$Target) {
    New-Item -ItemType SymbolicLink -Force -Path $Path -Target $Target | Out-Null
}

New-ConfigLink (Join-Path $env:USERPROFILE '.wezterm.lua') (Join-Path $Configs 'wezterm\wezterm.lua')
New-ConfigLink (Join-Path $tridactyl 'tridactyl.json') (Join-Path $Configs 'tridactyl\tridactyl.json')

# Windows PowerShell's Remove-Item -Recurse follows a directory link and deletes the target's files.
$existing = Get-Item -LiteralPath $themes -Force -ErrorAction SilentlyContinue
if ($existing.LinkType) {
    $existing.Delete()
} elseif ($existing) {
    Remove-Item -LiteralPath $themes -Recurse -Force
}
New-ConfigLink $themes (Join-Path $Configs 'tridactyl\themes')

Write-Host 'Symlinks created. Press any key to close...'
$null = $Host.UI.RawUI.ReadKey('NoEcho,IncludeKeyDown')
