$ErrorActionPreference = 'Stop'

$path = Join-Path (Get-Location) 'lib/main.dart'
$content = Get-Content -Path $path -Raw

if ($content -match "GuessInput\(") {
  # already integrated
  exit 0
}

# Find the children list closing bracket in GamePage's Column
# We insert right after the grid loop block (after the line containing '],') which closes the for-loop spread.
$pattern = "(?s)(class GamePage extends StatelessWidget \{.*?child: Column\(.*?children: \[.*?for \(var i = 0; i < _game\.guesses\.length; i\+\+\) \.\.\.\[.*?\r?\n\s*\],)(\s*\r?\n\s*\],)"

if ($content -notmatch $pattern) {
  throw "Could not locate insertion point in GamePage children list."
}

$insertion = "`r`n          const SizedBox(height: 10.0),`r`n          GuessInput(`r`n            onSubmitGuess: (String guess) {`r`n              print(guess);`r`n            },`r`n          ),"

$content = [regex]::Replace($content, $pattern, ('$1' + $insertion + '$2'))

Set-Content -Path $path -Value $content -NoNewline
