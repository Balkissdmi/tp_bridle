$ErrorActionPreference = 'Stop'

$path = Join-Path (Get-Location) 'README.md'
$content = Get-Content -Path $path -Raw

$marker = "## Git / GitHub (push)"
if ($content -notmatch [regex]::Escape($marker)) {
  throw "Marker section not found in README.md"
}

$tp4 = @'
## Travail du 4ᵉ TP — Entrées utilisateur (GuessInput)

Objectif : ajouter un widget `GuessInput` sous la grille afin que le joueur puisse saisir une devinette de **5 lettres** et la soumettre.

### Ce qui a été implémenté dans `main.dart`

- `GuessInput` (StatelessWidget)
  - Reçoit un callback : `final void Function(String) onSubmitGuess;`
  - Contient :
    - `TextEditingController` pour lire (`.text`) et vider (`.clear()`) le champ
    - `FocusNode` pour reprendre le focus après soumission
  - UI :
    - `Row`
    - `Expanded` + `TextField(maxLength: 5)` avec `OutlineInputBorder` arrondi
    - `IconButton` à droite (icône flèche) pour soumettre
  - Soumission factorisée dans `_onSubmit()` (DRY)
  - Validation simple : si `trim().length != 5`, la soumission est ignorée

- Intégration dans `GamePage`
  - Le `GuessInput` est affiché **sous la grille 5×5**
  - Le callback est branché (temporairement) sur un `print(guess)`

### Questions de réflexion — Réponses (TP4)

- **Pourquoi ne pas écrire directement `_game.guess()` dans `GuessInput` ?**
  - Parce que `GuessInput` doit rester un widget UI réutilisable, indépendant de la logique métier.
  - Le widget parent (`GamePage`) décide quoi faire avec la saisie (appeler `_game.guess`, afficher une erreur, déclencher `setState`, etc.).

- **Quel avantage pour les tests unitaires ?**
  - Tu peux tester `GuessInput` en lui passant un callback “fake” (mock) et vérifier qu’il est appelé avec la bonne chaîne, sans dépendre de `Game`.

- **Pourquoi `maxLength: 5` seul ne suffit pas ?**
  - Parce que `maxLength` compte aussi les espaces. Exemple : `'aback '` (4 lettres + espace) passe la limite mais n’est pas un mot valide.
  - D’où l’usage de `.trim()` + validation `length == 5`.

- **Comment afficher un message d’erreur sans StatefulWidget ?**
  - Une solution est d’utiliser un `ValueNotifier<String?>` et un `ValueListenableBuilder` pour mettre à jour `errorText` dans `InputDecoration`.
  - (Sinon, passer `GuessInput` en `StatefulWidget` dans un TP suivant.)

- **Que changer si le jeu utilise des mots de 6 lettres ?**
  - Mettre une constante (ex: `const wordLength = 5`) et l’utiliser partout :
    - `Word.empty()` / logique `Game`
    - `TextField.maxLength`
    - validation dans `_onSubmit()`
    - génération de la grille (nombre de colonnes)
'@

$parts = $content -split [regex]::Escape($marker), 2
$content = $parts[0].TrimEnd() + "`r`n`r`n" + $tp4 + "`r`n`r`n" + $marker + $parts[1]

Set-Content -Path $path -Value $content -NoNewline
