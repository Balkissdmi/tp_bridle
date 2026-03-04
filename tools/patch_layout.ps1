$ErrorActionPreference = 'Stop'

$path = Join-Path (Get-Location) 'lib/main.dart'
$content = Get-Content -Path $path -Raw

# 1) Replace MainApp's MaterialApp/Scaffold block to add AppBar and show GamePage
$oldMainApp = @'
class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: Scaffold(
        body: Center(
          child: Tile('A', HitType.hit),
        ),
      ),
    );
  }
}
'@

$newMainApp = @'
class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(
          title: Align(
            alignment: Alignment.centerLeft,
            child: Text('Birdle'),
          ),
        ),
        body: Center(
          child: GamePage(),
        ),
      ),
    );
  }
}
'@

if ($content -notmatch [regex]::Escape($newMainApp)) {
  if ($content -match [regex]::Escape($oldMainApp)) {
    $content = $content -replace [regex]::Escape($oldMainApp), [System.Text.RegularExpressions.Regex]::Escape($newMainApp)
    # Undo regex escaping artifacts by direct assignment (simpler):
    $content = ($content -replace [regex]::Escape([System.Text.RegularExpressions.Regex]::Escape($newMainApp)), $newMainApp)
  }
}

# If the exact old block wasn't found (e.g. formatting differences), do a targeted replace on the return const MaterialApp(...) snippet
if ($content -notmatch "appBar: AppBar") {
  $content = $content -replace "return const MaterialApp\(\s*home: Scaffold\(", "return MaterialApp(`r`n      home: Scaffold(`r`n        appBar: AppBar(`r`n          title: Align(`r`n            alignment: Alignment.centerLeft,`r`n            child: Text('Birdle'),`r`n          ),`r`n        ),"
  $content = $content -replace "child: Tile\('A', HitType\.hit\)", "child: GamePage()"
}

# 2) Insert GamePage before Tile class if not present
if ($content -notmatch "class GamePage extends StatelessWidget") {
  $gamePage = @'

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
          spacing: 5.0,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            for (var guess in _game.guesses)
              Row(
                spacing: 5.0,
                children: [
                  for (var letter in guess) Tile(letter.char, letter.type),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
'@

  $content = $content -replace "(?m)^class Tile extends StatelessWidget \{", ($gamePage + "`r`nclass Tile extends StatelessWidget {")
}

Set-Content -Path $path -Value $content -NoNewline
