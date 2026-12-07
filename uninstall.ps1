# Remove gdrive-play, its .chunks handler, and its user PATH entry on Windows.

$ErrorActionPreference = "Stop"

$InstallDir = if ($env:GDRIVE_PLAY_INSTALL_DIR) {
    $env:GDRIVE_PLAY_INSTALL_DIR
} else {
    Join-Path $env:LOCALAPPDATA "gdrive-play"
}

if (Test-Path -LiteralPath $InstallDir) {
    Remove-Item -LiteralPath $InstallDir -Recurse -Force
}

$ProgId = "gdrive-play.chunks"
$ExtKey = "HKCU:\Software\Classes\.chunks"
$ProgKey = "HKCU:\Software\Classes\$ProgId"

if (Test-Path -Path $ProgKey) {
    Remove-Item -Path $ProgKey -Recurse -Force
}

if (Test-Path -Path $ExtKey) {
    $Current = (Get-ItemProperty -Path $ExtKey -Name "(Default)" -ErrorAction SilentlyContinue)."(Default)"
    if ($Current -eq $ProgId) {
        Remove-Item -Path $ExtKey -Recurse -Force
    }
}

$UserPath = [Environment]::GetEnvironmentVariable("Path", "User")
if ($UserPath) {
    $NormalizedTarget = $InstallDir.TrimEnd("\")
    $Remaining = $UserPath -split ";" | Where-Object {
        $_ -ne "" -and $_.TrimEnd("\") -ine $NormalizedTarget
    }
    $NewUserPath = $Remaining -join ";"
    if ($NewUserPath -ne $UserPath) {
        [Environment]::SetEnvironmentVariable("Path", $NewUserPath, "User")
    }
}

Write-Host "Removed gdrive-play and its .chunks handler."
