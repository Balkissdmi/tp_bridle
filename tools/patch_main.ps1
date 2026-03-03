$ErrorActionPreference = 'Stop'

$path = Join-Path (Get-Location) 'lib/main.dart'
$content = Get-Content -Path $path -Raw

# 1) Add import 'game.dart'; after the Flutter material import
if ($content -notmatch "(?m)^import 'game\.dart';\s*$") {
  $content = $content -replace "(?m)^import 'package:flutter/material\.dart';\s*$", "import 'package:flutter/material.dart';`r`n`r`nimport 'game.dart';"
}

# 2) Switch entry widget to MainApp
$content = $content -replace "runApp\(const MyApp\(\)\);", "runApp(const MainApp());"

# 3) Insert MainApp + Tile definitions before MyApp (if not already present)
if ($content -notmatch "class MainApp extends StatelessWidget") {
  $insert = @'
class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: Tile('A', HitType.hit),
        ),
      ),
    );
  }
}

class Tile extends StatelessWidget {
  const Tile(this.letter, this.hitType, {super.key});

  final String letter;
  final HitType hitType;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        color: switch (hitType) {
          HitType.hit => Colors.green,
          HitType.partial => Colors.yellow,
          HitType.miss => Colors.grey,
          _ => Colors.white,
        },
      ),
      child: Center(
        child: Text(
          letter.toUpperCase(),
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
    );
  }
}

'@

  $content = $content -replace "(?m)^class MyApp extends StatelessWidget \{", ($insert + "class MyApp extends StatelessWidget {")
}

Set-Content -Path $path -Value $content -NoNewline
