param([ValidateSet('analyze','test','build','checks')][string]$Action='checks')
$ErrorActionPreference='Stop'
Push-Location (Split-Path $PSScriptRoot -Parent)
try {
  switch ($Action) {
    'analyze' { dart analyze lib test tool }
    'test' { flutter test }
    'build' { flutter pub get; if($LASTEXITCODE -ne 0){exit $LASTEXITCODE}; flutter build apk --debug --target-platform android-arm64 }
    'checks' { dart tool/domain_checks.dart; if($LASTEXITCODE -ne 0){exit $LASTEXITCODE}; dart tool/payroll_checks.dart }
  }
  exit $LASTEXITCODE
} finally { Pop-Location }
