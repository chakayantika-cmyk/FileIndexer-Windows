
$ErrorActionPreference = "Stop"

$repoUrl = "https://github.com/chakayantika-cmyk/FileIndexer-Windows/archive/refs/heads/main.zip"
$installDir = Join-Path $env:LOCALAPPDATA "FileIndexer-Windows"
$startMenuDir = Join-Path $env:APPDATA "Microsoft\Windows\Start Menu\Programs\FileIndexer"
$tempDir = Join-Path $env:TEMP "FileIndexer-Setup"

function Show-Step {
    param([string]$Message)

    Write-Host "[>] $Message" -ForegroundColor Cyan
}

try {
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host "       FileIndexer for Windows" -ForegroundColor Cyan
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host ""

    Show-Step "Downloading FileIndexer..."
    New-Item -ItemType Directory -Force -Path $tempDir | Out-Null

    $zipFile = Join-Path $tempDir "package.zip"

    Invoke-WebRequest -Uri $repoUrl -OutFile $zipFile

    Show-Step "Extracting application package..."
    Expand-Archive -Path $zipFile -DestinationPath $tempDir -Force

    $repoFolder = Get-ChildItem $tempDir -Directory |
        Where-Object { Test-Path (Join-Path $_.FullName "app") } |
        Select-Object -First 1

    if (!$repoFolder) {
        throw "Application folder not found in package."
    }

    $appSource = Join-Path $repoFolder.FullName "app"

    if (!(Test-Path (Join-Path $appSource "FileIndexer.exe"))) {
        throw "FileIndexer.exe not found."
    }

    Show-Step "Installing application files..."
    New-Item -ItemType Directory -Force -Path $installDir | Out-Null

    Copy-Item "$appSource\*" $installDir -Recurse -Force

    Show-Step "Configuring Start Menu..."

    New-Item -ItemType Directory -Force -Path $startMenuDir | Out-Null

    $shortcutPath = Join-Path $startMenuDir "FileIndexer.lnk"

    $shell = New-Object -ComObject WScript.Shell
    $shortcut = $shell.CreateShortcut($shortcutPath)

    $shortcut.TargetPath = Join-Path $installDir "FileIndexer.exe"
    $shortcut.WorkingDirectory = $installDir
    $shortcut.Description = "Launch FileIndexer for Windows"
    $shortcut.Save()

    Show-Step "Cleaning temporary installation files..."
    Remove-Item $tempDir -Recurse -Force

    Write-Host ""
    Write-Host "========================================" -ForegroundColor Green
    Write-Host "       INSTALLATION SUCCESSFUL" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Green
    Write-Host ""
    Write-Host "FileIndexer has been installed successfully." -ForegroundColor White
    Write-Host ""
    Write-Host "Installation Directory:" -ForegroundColor Gray
    Write-Host $installDir -ForegroundColor White
    Write-Host ""
    Write-Host "Launch FileIndexer from the Windows Start Menu." -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Thank you for installing FileIndexer." -ForegroundColor Green
    Write-Host ""

}
catch {
    Write-Host ""
    Write-Host "INSTALLATION FAILED" -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    Write-Host ""
    exit 1
}
