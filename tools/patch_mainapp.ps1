$ErrorActionPreference = 'Stop'

$path = Join-Path (Get-Location) 'lib/main.dart'
$content = Get-Content -Path $path -Raw

# Replace the body of MainApp.build to include AppBar and GamePage
$pattern = "(?s)class MainApp extends StatelessWidget \{.*?\@override\s*Widget build\(BuildContext context\) \{.*?\}\s*\}"

$replacement = @'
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

if ($content -match $pattern) {
  $content = [regex]::Replace($content, $pattern, $replacement, 'IgnoreCase')
} else {
  throw "MainApp block not found."
}

Set-Content -Path $path -Value $content -NoNewline
