# DeveloperSet Windows Installer (PowerShell)
$ErrorActionPreference = "Stop"

$Repo = "BleckWolf25/DeveloperSet"
$InstallDir = "$env:LOCALAPPDATA\Programs\DeveloperSet\bin"

Write-Host "🚀 Installing DeveloperSet for Windows (amd64)..." -ForegroundColor Purple

if (!(Test-Path $InstallDir)) {
    New-Item -ItemType Directory -Force -Path $InstallDir | Out-Null
}

$ZipUrl = "https://github.com/$Repo/releases/latest/download/developerset_windows_amd64.zip"
$ZipPath = "$env:TEMP\developerset.zip"

Invoke-WebRequest -Uri $ZipUrl -OutFile $ZipPath
Expand-Archive -Path $ZipPath -DestinationPath $InstallDir -Force
Remove-Item $ZipPath -Force

# Add to User PATH if not present
$UserPath = [Environment]::GetEnvironmentVariable("Path", "User")
if ($UserPath -notlike "*$InstallDir*") {
    [Environment]::SetEnvironmentVariable("Path", "$UserPath;$InstallDir", "User")
    Write-Host "Added $InstallDir to User PATH." -ForegroundColor Green
}

Write-Host "✨ DeveloperSet installed successfully to $InstallDir\developerset.exe!" -ForegroundColor Green
Write-Host "Restart your terminal and run 'developerset init' or 'developerset apply' to get started." -ForegroundColor Cyan
