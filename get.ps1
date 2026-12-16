# Net Quest web installer: downloads the newest version and makes the desktop app (it then updates itself).
$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$feed = 'https://yasinjehan2009-sketch.github.io/net-quest/'
$dest = Join-Path $env:USERPROFILE 'Net Quest'
Write-Host 'Downloading Net Quest...' -ForegroundColor Cyan
$r = Invoke-RestMethod ($feed + 'version.json?t=' + [DateTime]::UtcNow.Ticks)
New-Item -ItemType Directory -Force $dest | Out-Null
$n = 0
foreach ($f in $r.files) {
  $to = Join-Path $dest $f; New-Item -ItemType Directory -Force (Split-Path $to) | Out-Null
  Invoke-WebRequest ($feed + ($f -replace ' ', '%20') + '?v=' + $r.version) -OutFile $to -UseBasicParsing
  $n++; Write-Progress -Activity 'Downloading Net Quest' -PercentComplete ($n * 100 / $r.files.Count)
}
$r | ConvertTo-Json -Depth 4 | Set-Content (Join-Path $dest 'version.json') -Encoding UTF8
& (Join-Path $dest 'install.ps1') -Source $dest | Out-Null
Write-Host "Done! Net Quest version $($r.version) is on your desktop." -ForegroundColor Green
Start-Process (Join-Path ([Environment]::GetFolderPath('Desktop')) 'Net Quest.lnk')
