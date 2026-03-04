$ErrorActionPreference = 'Stop'

$path = Join-Path (Get-Location) 'lib/main.dart'
$content = Get-Content -Path $path -Raw

if ($content -match "package:flutter/foundation.dart") {
  exit 0
}

$prefix = "import 'package:flutter/foundation.dart';`r`n"

# Keep existing content as-is, just prefix with the new import
Set-Content -Path $path -Value ($prefix + $content) -NoNewline
