# Net Quest launcher: checks online for a newer version, installs it, then opens the game.
$ErrorActionPreference = 'SilentlyContinue'
$here = $PSScriptRoot
try {
  $loc = Get-Content (Join-Path $here 'version.json') -Raw | ConvertFrom-Json
  if ($loc.feed) {
    $r = Invoke-RestMethod ($loc.feed + 'version.json?t=' + [DateTime]::UtcNow.Ticks) -TimeoutSec 5
    if ([int]$r.version -gt [int]$loc.version -and $r.files) {
      $tmp = Join-Path $env:TEMP 'netquest-update'
      if (Test-Path $tmp) { Remove-Item $tmp -Recurse -Force }
      New-Item -ItemType Directory $tmp | Out-Null
      $ok = $true
      foreach ($f in $r.files) {
        $to = Join-Path $tmp $f; New-Item -ItemType Directory -Force (Split-Path $to) | Out-Null
        try { Invoke-WebRequest ($loc.feed + ($f -replace ' ', '%20') + '?v=' + $r.version) -OutFile $to -TimeoutSec 30 -UseBasicParsing -ErrorAction Stop } catch { $ok = $false; break }
      }
      if ($ok) {
        foreach ($f in $r.files) { $dst = Join-Path $here $f; New-Item -ItemType Directory -Force (Split-Path $dst) | Out-Null; Copy-Item (Join-Path $tmp $f) $dst -Force }
        $r | ConvertTo-Json -Depth 4 | Set-Content (Join-Path $here 'version.json') -Encoding UTF8
      }
      Remove-Item $tmp -Recurse -Force
    }
  }
} catch {}
$edge = @("${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe", "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe") | Where-Object { Test-Path $_ } | Select-Object -First 1
$url = ([System.Uri](Join-Path $here 'index.html')).AbsoluteUri
Start-Process $edge "--app=`"$url`" --window-size=1400,880"
