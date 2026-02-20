# fix_build.ps1
# This script helps resolve Flutter build failures on Windows caused by file locks.

Write-Host "Stopping all Dart and Chrome processes..." -ForegroundColor Cyan
taskkill /F /IM dart.exe /T 2>$null
taskkill /F /IM chrome.exe /T 2>$null

$tempDir = "C:\Users\Jiya\AppData\Local\Temp"
Write-Host "Attempting to clean Flutter temporary directories in $tempDir..." -ForegroundColor Cyan

Get-ChildItem -Path $tempDir -Filter "flutter_tools.*" -Directory | ForEach-Object {
    Write-Host "Deleting $($_.FullName)..."
    try {
        Remove-Item -Path $_.FullName -Recurse -Force -ErrorAction Stop
    } catch {
        Write-Host "Warning: Could not delete $($_.FullName). It may still be in use." -ForegroundColor Yellow
    }
}

Write-Host "Running flutter clean..." -ForegroundColor Cyan
flutter clean

Write-Host "Running flutter pub get..." -ForegroundColor Cyan
flutter pub get

Write-Host "Cleanup complete. You can now run 'flutter run -d chrome' safely." -ForegroundColor Green
