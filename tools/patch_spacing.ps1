$ErrorActionPreference = 'Stop'

$path = Join-Path (Get-Location) 'lib/main.dart'
$content = Get-Content -Path $path -Raw

$pattern = "(?s)class GamePage extends StatelessWidget \{.*?\n\}"  # first closing brace of the class

$replacement = @'
class GamePage extends StatelessWidget {
  GamePage({super.key});

  // Instance du jeu — contient la logique métier (game.dart)
  final Game _game = Game();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            for (var i = 0; i < _game.guesses.length; i++) ...[
              if (i > 0) const SizedBox(height: 5.0),
              Row(
                children: [
                  for (var j = 0; j < _game.guesses[i].length; j++) ...[
                    if (j > 0) const SizedBox(width: 5.0),
                    Tile(_game.guesses[i][j].char, _game.guesses[i][j].type),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
'@

if ($content -match $pattern) {
  $content = [regex]::Replace($content, $pattern, $replacement, 'IgnoreCase')
} else {
  throw "GamePage block not found."
}

Set-Content -Path $path -Value $content -NoNewline
