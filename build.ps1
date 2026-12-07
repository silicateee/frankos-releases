# Builds the Windows installer: downloads the official Mac release, applies
# windows.patch to it, and packages the result into dist\.
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

$url = 'https://github.com/kyleoparr-cell/frankos-releases/releases/download/v0.3.4/FrankOS-0.3.4-arm64-mac.zip'
$sha256 = '1b745b01f0be187e2b801beae0032d1756f16a87d8cfec95bc711d6b2cf8d500'
$work = Join-Path $PSScriptRoot 'work'
$app = Join-Path $work 'app'
$zip = Join-Path $work 'mac.zip'

function Assert-Success($step) { if ($LASTEXITCODE -ne 0) { throw "$step failed (exit code $LASTEXITCODE)." } }

foreach ($tool in 'git', 'npm.cmd') {
  if (-not (Get-Command $tool -ErrorAction SilentlyContinue)) { throw "$tool was not found. Install Git and Node.js first (see README.md)." }
}

if (Test-Path $work) { Remove-Item $work -Recurse -Force }
New-Item -ItemType Directory $app | Out-Null

Write-Host 'Downloading the official FrankOS release...'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
Invoke-WebRequest $url -OutFile $zip -UseBasicParsing
if ((Get-FileHash $zip -Algorithm SHA256).Hash -ne $sha256) { throw 'The download does not match the expected checksum.' }

& "$env:SystemRoot\System32\tar.exe" -xf $zip -C $work 'FrankOS.app/Contents/Resources'
Assert-Success 'Unpacking the release'
$resources = Join-Path $work 'FrankOS.app\Contents\Resources'
& npx.cmd --yes '@electron/asar@4.3.4' extract "$resources\app.asar" $app
Assert-Success 'Extracting the app'
Remove-Item "$app\node_modules" -Recurse -Force

Copy-Item "$PSScriptRoot\package.json", "$PSScriptRoot\package-lock.json" $app -Force
Push-Location $app
try {
  # Keeps git from treating the app folder as part of this repository.
  $env:GIT_CEILING_DIRECTORIES = $work -replace '\\', '/'
  & git -c core.autocrlf=false apply --whitespace=nowarn "$PSScriptRoot\windows.patch"
  Assert-Success 'Applying windows.patch'
  # The points system, which this port leaves out.
  Remove-Item harness/frankpoints.js, harness/frank-submit-stats.js, harness/tracker-stats.js
  # The original window, which app.html replaces.
  Get-ChildItem harness/ui -File | Where-Object Name -NotIn 'app.html', 'app.css', 'app.js', 'app-preload.js', 'main.js', 'persona-icons.js' | Remove-Item

  Add-Type -AssemblyName System.Drawing

  # The .icns holds PNGs: keep the biggest as the app icon.
  $icns = [IO.File]::ReadAllBytes("$resources\icon.icns")
  $start = 0; $size = 0; $at = 8
  while ($at + 8 -lt $icns.Length) {
    $length = ([int]$icns[$at + 4] -shl 24) -bor ([int]$icns[$at + 5] -shl 16) -bor ([int]$icns[$at + 6] -shl 8) -bor [int]$icns[$at + 7]
    if ($length -lt 8) { throw 'Unreadable icon.icns.' }
    if ($icns[$at + 8] -eq 0x89 -and $icns[$at + 9] -eq 0x50 -and $length - 8 -gt $size) { $start = $at + 8; $size = $length - 8 }
    $at += $length
  }
  if ($size -eq 0) { throw 'No PNG found in icon.icns.' }
  New-Item -ItemType Directory build -Force | Out-Null
  [IO.File]::WriteAllBytes("$app\build\icon.png", [byte[]]$icns[$start..($start + $size - 1)])

  # The tray icons are black outlines, invisible on a dark taskbar: fill
  # everything the outline encloses with white.
  foreach ($file in Get-ChildItem "$app\engine\tray-icons\*.png") {
    $source = [Drawing.Image]::FromFile($file.FullName)
    $icon = New-Object Drawing.Bitmap $source
    $source.Dispose()
    $w = $icon.Width; $h = $icon.Height
    $outside = New-Object 'bool[,]' $w, $h
    $queue = New-Object 'Collections.Generic.Queue[Drawing.Point]'
    $queue.Enqueue((New-Object Drawing.Point 0, 0))
    while ($queue.Count) {
      $p = $queue.Dequeue()
      if ($p.X -lt 0 -or $p.Y -lt 0 -or $p.X -ge $w -or $p.Y -ge $h) { continue }
      if ($outside[$p.X, $p.Y] -or $icon.GetPixel($p.X, $p.Y).A -gt 100) { continue }
      $outside[$p.X, $p.Y] = $true
      foreach ($d in @(1, 0), @(-1, 0), @(0, 1), @(0, -1)) { $queue.Enqueue((New-Object Drawing.Point ($p.X + $d[0]), ($p.Y + $d[1]))) }
    }
    for ($x = 0; $x -lt $w; $x++) {
      for ($y = 0; $y -lt $h; $y++) {
        if ($outside[$x, $y]) { continue }
        $c = $icon.GetPixel($x, $y)
        $rgb = foreach ($v in $c.R, $c.G, $c.B) { [int](($v * $c.A + 255 * (255 - $c.A)) / 255) }
        $icon.SetPixel($x, $y, [Drawing.Color]::FromArgb(255, $rgb[0], $rgb[1], $rgb[2]))
      }
    }
    $icon.Save($file.FullName, [Drawing.Imaging.ImageFormat]::Png)
    $icon.Dispose()
  }

  & npm.cmd ci
  Assert-Success 'Installing dependencies'
  & npm.cmd run dist
  Assert-Success 'Building the installer'
} finally {
  Pop-Location
  Remove-Item Env:GIT_CEILING_DIRECTORIES -ErrorAction SilentlyContinue
}

$dist = Join-Path $PSScriptRoot 'dist'
New-Item -ItemType Directory $dist -Force | Out-Null
Copy-Item "$app\dist\FrankOS-Setup-*.exe" $dist -Force
Write-Host "Done. The installer is in $dist"
