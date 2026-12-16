# Net Quest launcher: checks online for a newer version, installs it, then opens the game.
$ErrorActionPreference = 'SilentlyContinue'
$here = $PSScriptRoot
try {
  $loc = Get-Content (Join-Path $here 'version.json') -Raw | ConvertFrom-Json
  if ($loc.feed) {
    $r = Invoke-RestMethod ($loc.feed + 'version.json?t=' + [DateTime]::UtcNow.Ticks) -TimeoutSec 5
    if ([int]$r.version -gt [int]$loc.version -and $r.files) {
      $tmp = Join-Path $env:TEMP 'netquest-update'
      Remove-Item $tmp -Recurse -Force; New-Item -ItemType Directory $tmp | Out-Null
      $ok = $true
      foreach ($f in $r.files) {
        $to = Join-Path $tmp $f; New-Item -ItemType Directory -Force (Split-Path $to) | Out-Null
        try { Invoke-WebRequest ($loc.feed + ($f -replace ' ', '%20')) -OutFile $to -TimeoutSec 30 -UseBasicParsing -ErrorAction Stop } catch { $ok = $false; break }
      }
      if ($ok) { Copy-Item (Join-Path $tmp '*') $here -Recurse -Force }
      Remove-Item $tmp -Recurse -Force
    }
  }
} catch {}
$edge = @("${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe", "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe") | Where-Object { Test-Path $_ } | Select-Object -First 1
$url = ([System.Uri](Join-Path $here 'index.html')).AbsoluteUri
Start-Process $edge "--app=`"$url`" --window-size=1400,880"
