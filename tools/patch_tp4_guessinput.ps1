$ErrorActionPreference = 'Stop'

$path = Join-Path (Get-Location) 'lib/main.dart'
$content = Get-Content -Path $path -Raw

# 1) Insert GuessInput class before Tile (if not already present)
if ($content -notmatch "class GuessInput extends StatelessWidget") {
  $guessInput = @'

class GuessInput extends StatelessWidget {
  GuessInput({super.key, required this.onSubmitGuess});

  final void Function(String) onSubmitGuess;

  final TextEditingController _textEditingController = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  void _onSubmit() {
    final texte = _textEditingController.text.trim();

    if (texte.length != 5) {
      _focusNode.requestFocus();
      return;
    }

    onSubmitGuess(texte);
    _textEditingController.clear();
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              maxLength: 5,
              decoration: const InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(35)),
                ),
                hintText: 'Mot de 5 lettres...',
              ),
              controller: _textEditingController,
              autofocus: true,
              focusNode: _focusNode,
              onSubmitted: (_) => _onSubmit(),
            ),
          ),
        ),
        IconButton(
          padding: EdgeInsets.zero,
          icon: const Icon(Icons.arrow_circle_up),
          onPressed: _onSubmit,
        ),
      ],
    );
  }
}
'@

  $content = $content -replace "(?m)^class Tile extends StatelessWidget \{", ($guessInput + "`r`nclass Tile extends StatelessWidget {")
}

# 2) Add GuessInput under the grid in GamePage
# We'll inject a SizedBox(height: 10) then GuessInput(...) after the grid loop.
if ($content -notmatch "GuessInput\(") {
  $needle = "for (var i = 0; i < _game.guesses.length; i++) ...["
  if ($content -notmatch [regex]::Escape($needle)) {
    throw "GamePage grid loop not found."
  }

  # Insert after the end of the grid loop (the line containing '],\r\n          ],')
  $content = $content -replace "(?s)(children:\s*\[\s*\r?\n\s*for \(var i = 0; i < _game\.guesses\.length; i\+\+\) \.\.\.\[.*?\r?\n\s*\],\s*\r?\n\s*\],)", ('$1' + "`r`n          const SizedBox(height: 10.0),`r`n          GuessInput(`r`n            onSubmitGuess: (String guess) {`r`n              print(guess);`r`n            },`r`n          ),")
}

Set-Content -Path $path -Value $content -NoNewline
