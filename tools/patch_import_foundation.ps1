$ErrorActionPreference = 'Stop'

$path = Join-Path (Get-Location) 'lib/main.dart'
$content = Get-Content -Path $path -Raw

if ($content -match "package:flutter/foundation.dart") {
  exit 0
}

$lines = $content -split "\r?\n", 0, "RegexMatch"

# Insert foundation import at the very top
$foundation = "import 'package:flutter/foundation.dart';"

# Avoid duplicating if file begins with BOM or empty line
if ($lines.Count -gt 0) {
  $newLines = @($foundation) + $lines
} else {
  $newLines = @($foundation)
}

# Preserve newline style: if original contains CRLF, write CRLF; otherwise LF
$nl = ($content -match "\r\n") ? "`r`n" : "`n"
$newContent = ($newLines -join $nl)

Set-Content -Path $path -Value $newContent -NoNewline
