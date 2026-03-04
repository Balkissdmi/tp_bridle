$ErrorActionPreference = 'Stop'

$path = Join-Path (Get-Location) 'lib/main.dart'
$content = Get-Content -Path $path -Raw

# Remove the foundation import line if present (keep the rest unchanged)
$content = $content -replace "(?m)^import 'package:flutter/foundation\.dart';\r?\n", ""

Set-Content -Path $path -Value $content -NoNewline
