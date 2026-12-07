# Install gdrive-play on Windows into %LOCALAPPDATA%\gdrive-play,
# add it to the user PATH, and register .chunks double-click resume.

$ErrorActionPreference = "Stop"

function Test-Python3 {
    if (Get-Command py -ErrorAction SilentlyContinue) {
        $ver = & py -3 --version 2>&1
        if ($LASTEXITCODE -eq 0 -and "$ver" -match "^Python 3\.") {
            return $true
        }
    }
    if (Get-Command python -ErrorAction SilentlyContinue) {
        $ver = & python --version 2>&1
        if ($LASTEXITCODE -eq 0 -and "$ver" -match "^Python 3\.") {
            return $true
        }
    }
    return $false
}

if (-not (Test-Python3)) {
    Write-Error "Python 3 was not found. Install Python 3 from https://www.python.org/downloads/ (check 'Add python.exe to PATH') and run this installer again."
    exit 1
}

$RepoDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$InstallDir = if ($env:GDRIVE_PLAY_INSTALL_DIR) {
    $env:GDRIVE_PLAY_INSTALL_DIR
} else {
    Join-Path $env:LOCALAPPDATA "gdrive-play"
}

New-Item -ItemType Directory -Path $InstallDir -Force | Out-Null

$ScriptDest = Join-Path $InstallDir "gdrive-play.py"
$CmdDest = Join-Path $InstallDir "gdrive-play.cmd"

Copy-Item -LiteralPath (Join-Path $RepoDir "bin\gdrive-play") -Destination $ScriptDest -Force

$CmdContent = @(
    "@echo off"
    "where py >nul 2>&1"
    "if %errorlevel%==0 ("
    '    py -3 "%~dp0gdrive-play.py" %*'
    ") else ("
    '    python "%~dp0gdrive-play.py" %*'
    ")"
    ""
) -join "`r`n"
[System.IO.File]::WriteAllText($CmdDest, $CmdContent, [System.Text.UTF8Encoding]::new($false))

Write-Host "Installed gdrive-play to $InstallDir"

# Register .chunks file handler for the current user (no admin rights needed).
$ProgId = "gdrive-play.chunks"
$ExtKey = "HKCU:\Software\Classes\.chunks"
$ProgKey = "HKCU:\Software\Classes\$ProgId"
$CmdKey = "$ProgKey\shell\open\command"

New-Item -Path $ExtKey -Force | Out-Null
Set-ItemProperty -Path $ExtKey -Name "(Default)" -Value $ProgId

New-Item -Path $CmdKey -Force | Out-Null
Set-ItemProperty -Path $ProgKey -Name "(Default)" -Value "gdrive-play resumable download"
Set-ItemProperty -Path $CmdKey -Name "(Default)" -Value "cmd.exe /c `"`"$CmdDest`" `"%1`"`""

Write-Host "Registered .chunks double-click handler."

# Add install directory to user PATH if not already present.
$UserPath = [Environment]::GetEnvironmentVariable("Path", "User")
$Entries = @()
if ($UserPath) {
    $Entries = $UserPath -split ";" | Where-Object { $_ -ne "" }
}

$NormalizedTarget = $InstallDir.TrimEnd("\")
$AlreadyInPath = $false
foreach ($Entry in $Entries) {
    if ($Entry.TrimEnd("\") -ieq $NormalizedTarget) {
        $AlreadyInPath = $true
        break
    }
}

if (-not $AlreadyInPath) {
    $NewUserPath = ($Entries + $InstallDir) -join ";"
    [Environment]::SetEnvironmentVariable("Path", $NewUserPath, "User")
    Write-Host ""
    Write-Host "Added $InstallDir to your user PATH."
    Write-Host "Close and open a new terminal window before running gdrive-play."
} else {
    Write-Host ""
    Write-Host "$InstallDir is already in your user PATH."
}
