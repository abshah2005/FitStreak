# One-time setup on Windows (PowerShell). Run from the project folder:
#   powershell -ExecutionPolicy Bypass -File .\setup.ps1
$ErrorActionPreference = 'Stop'

function Step($name, [scriptblock]$action) {
    Write-Host "==> $name" -ForegroundColor Cyan
    & $action
    if ($LASTEXITCODE -ne 0) { throw "Step failed: $name" }
}

Step 'Generating the Android project (your lib/ and test/ are kept as-is)' {
    flutter create . --platforms=android --org com.shamaim --project-name storefront
}
Step 'Installing packages' { flutter pub get }
Step 'Applying Android security settings' { dart run tool/patch_android.dart }

Write-Host '==> Static analysis' -ForegroundColor Cyan
flutter analyze

Step 'Tests' { flutter test }

Write-Host ''
Write-Host 'Done. Plug in a device or start an emulator, then run:  flutter run' -ForegroundColor Green
