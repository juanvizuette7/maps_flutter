Param(
  [switch]$CreatePlatforms
)

Write-Host "Installing pub dependencies..." -ForegroundColor Cyan
flutter pub get

if ($CreatePlatforms) {
  Write-Host "Creating platform folders (android/ios/web/windows/macos/linux)..." -ForegroundColor Cyan
  flutter create .
}

Write-Host "Done." -ForegroundColor Green

