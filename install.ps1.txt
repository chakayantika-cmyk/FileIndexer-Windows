
$ErrorActionPreference = "Stop"

$repo = "https://github.com/chakayantika-cmyk/FileIndexer-Windows/archive/refs/heads/main.zip"
$installDir = "$env:LOCALAPPDATA\FileIndexer-Windows"
$tempDir = Join-Path $env:TEMP "FileIndexer-Install"
$zipFile = Join-Path $tempDir "project.zip"

Write-Host "Installing FileIndexer-Windows..." -ForegroundColor Cyan

New-Item -ItemType Directory -Force -Path $tempDir | Out-Null

Invoke-WebRequest -Uri $repo -OutFile $zipFile

Expand-Archive -Path $zipFile -DestinationPath $tempDir -Force

$appSource = Join-Path $tempDir "FileIndexer-Windows-main\app"

if (!(Test-Path (Join-Path $appSource "FileIndexer.exe"))) {
    throw "FileIndexer.exe not found in repository archive."
}

New-Item -ItemType Directory -Force -Path $installDir | Out-Null

Copy-Item "$appSource\*" $installDir -Recurse -Force

$shortcutPath = "$env:USERPROFILE\Desktop\FileIndexer.lnk"

$ws = New-Object -ComObject WScript.Shell
$shortcut = $ws.CreateShortcut($shortcutPath)
$shortcut.TargetPath = Join-Path $installDir "fileindexer.bat"
$shortcut.WorkingDirectory = $installDir
$shortcut.Save()

Remove-Item $tempDir -Recurse -Force

Write-Host "FileIndexer installed successfully!" -ForegroundColor Green
Write-Host "Desktop shortcut created."
