# Installs Git and Node.js if they're missing, builds FrankOS with build.ps1,
# installs it and opens it. Started by Install-FrankOS.cmd.
$ErrorActionPreference = 'Stop'

function Update-Path {
  $env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [Environment]::GetEnvironmentVariable('Path', 'User')
}

function Test-Git { [bool](Get-Command git.exe -ErrorAction SilentlyContinue) }

function Test-Node {
  if (-not (Get-Command node.exe -ErrorAction SilentlyContinue) -or -not (Get-Command npm.cmd -ErrorAction SilentlyContinue)) { return $false }
  [version]((& node.exe --version) -replace '^v|-.*$') -ge [version]'22.12'
}

function Install-Tool($name, $id, $site, $test) {
  if (& $test) { Write-Host "$name is already installed."; return }
  if (-not (Get-Command winget -ErrorAction SilentlyContinue)) { throw "Windows Package Manager (winget) was not found. Install $name from $site, then run this again." }
  Write-Host "Installing $name. Windows may ask for permission..."
  & winget install --id $id --exact --source winget --silent --accept-package-agreements --accept-source-agreements | Out-Host
  # winget's exit code also reports harmless things, so check the tool itself.
  Update-Path
  if (-not (& $test)) { throw "$name could not be installed, or an older version is in the way. Install it from $site, then run this again." }
}

try {
  if (-not [Environment]::Is64BitOperatingSystem) { throw 'FrankOS needs 64-bit Windows 10 or 11.' }
  Install-Tool 'Git' 'Git.Git' 'https://git-scm.com/download/win' ${function:Test-Git}
  Install-Tool 'Node.js 22.12 or newer' 'OpenJS.NodeJS.LTS' 'https://nodejs.org' ${function:Test-Node}

  Write-Host 'Building FrankOS. This takes a few minutes...'
  & powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$PSScriptRoot\build.ps1" | Out-Host
  if ($LASTEXITCODE -ne 0) { throw 'FrankOS could not be built. The error is shown above.' }

  Write-Host 'Installing FrankOS...'
  $setup = Get-ChildItem "$PSScriptRoot\dist\FrankOS-Setup-*.exe" | Sort-Object LastWriteTime | Select-Object -Last 1
  $process = Start-Process $setup.FullName '/S' -Wait -PassThru
  $app = "$env:LOCALAPPDATA\Programs\frankos\FrankOS.exe"
  if ($process.ExitCode -ne 0 -or -not (Test-Path $app)) { throw "FrankOS could not be installed (exit code $($process.ExitCode))." }

  Start-Process $app
  Write-Host 'FrankOS is installed and open. You can also find it in the Start menu.' -ForegroundColor Green
} catch {
  Write-Host "`n$($_.Exception.Message)" -ForegroundColor Red
  exit 1
}
