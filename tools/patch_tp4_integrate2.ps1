$ErrorActionPreference = 'Stop'

$path = Join-Path (Get-Location) 'lib/main.dart'
$content = Get-Content -Path $path -Raw

# If already present, nothing to do
if ($content -match "GuessInput\(\s*\r?\n\s*onSubmitGuess") {
  exit 0
}

# Insert GuessInput right after the grid loop in GamePage's Column children
$pattern = "(?s)(class GamePage extends StatelessWidget \{.*?child: Column\(.*?children: \[\s*)(for \(var i = 0; i < _game\\.guesses\\.length; i\\+\\+\) \\.\\.\\.\\[.*?\r?\n\s*\],)(\s*\r?\n\s*\],)"

if ($content -notmatch $pattern) {
  throw "Insertion point not found in GamePage."
}

$guessBlock = @'

          const SizedBox(height: 10.0),
          GuessInput(
            onSubmitGuess: (String guess) {
              print(guess);
            },
          ),
'@

$content = [regex]::Replace(
  $content,
  $pattern,
  ('$1' + '$2' + $guessBlock + '$3'),
  [System.Text.RegularExpressions.RegexOptions]::IgnoreCase
)

Set-Content -Path $path -Value $content -NoNewline
