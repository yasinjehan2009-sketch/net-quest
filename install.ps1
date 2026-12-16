# Installs Net Quest as a desktop app with auto-updates: copies the game and makes desktop + Start Menu shortcuts.
param([string]$Source = (Join-Path $PSScriptRoot '..\Net Quest XP'))
$ErrorActionPreference = 'Stop'
$src = (Resolve-Path $Source).Path.TrimEnd('\')
$dest = Join-Path $env:USERPROFILE 'Net Quest'
if ($src -ne $dest) {
  if (Test-Path $dest) { Remove-Item $dest -Recurse -Force }
  Copy-Item $src $dest -Recurse
}
$ps = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
$launcher = Join-Path $dest 'Launcher.ps1'
$shell = New-Object -ComObject WScript.Shell
$places = @([Environment]::GetFolderPath('Desktop'), (Join-Path ([Environment]::GetFolderPath('StartMenu')) 'Programs'))
foreach ($dir in $places) {
  $lnk = $shell.CreateShortcut((Join-Path $dir 'Net Quest.lnk'))
  $lnk.TargetPath = $ps
  $lnk.Arguments = "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$launcher`""
  $lnk.WindowStyle = 7
  $lnk.IconLocation = (Join-Path $dest 'NetQuest.ico') + ',0'
  $lnk.WorkingDirectory = $dest
  $lnk.Description = 'Net Quest - a networking adventure'
  $lnk.Save()
  "Shortcut: " + (Join-Path $dir 'Net Quest.lnk')
}
"Installed to $dest"
