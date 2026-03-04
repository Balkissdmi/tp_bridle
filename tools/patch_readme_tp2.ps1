$ErrorActionPreference = 'Stop'

$path = Join-Path (Get-Location) 'README.md'
$content = Get-Content -Path $path -Raw

$marker = "## Git / GitHub (push)"
if ($content -notmatch [regex]::Escape($marker)) {
  throw "Marker section not found in README.md"
}

$tp2 = @'
## Travail du 2ᵉ TP — Mise en page (Birdle)

Ce dépôt contient aussi le **travail du 2ᵉ TP**, qui est la suite directe du TP sur les fondamentaux des widgets.
Objectif : construire la **structure complète de l’interface** du jeu Birdle (variante de Wordle), avec :

- Une **AppBar** dans le `Scaffold` (titre "Birdle" aligné à gauche)
- Une **grille 5×5** de tuiles (`Tile`) générée dynamiquement depuis la logique du jeu (`Game`)

### Ce qui a été implémenté dans `main.dart`

- `MainApp`
  - `Scaffold(appBar: ..., body: ...)`
  - AppBar : `Align(alignment: Alignment.centerLeft, child: Text('Birdle'))`
  - Body : `GamePage()`
- `GamePage`
  - Contient une instance : `final Game _game = Game();`
  - Construit une grille :
    - 5 lignes (à partir de `_game.guesses`)
    - 5 tuiles par ligne (à partir des `Letter` du `Word`)
  - Grille centrée horizontalement (`Center` + `crossAxisAlignment: CrossAxisAlignment.center`)

Note : la propriété `spacing` sur `Row`/`Column` dépend de la version de Flutter. Dans ce projet, l’espacement est fait avec des `SizedBox(height: 5)` et `SizedBox(width: 5)` pour rester compatible.

### Questions de réflexion — Réponses (TP2)

#### Pourquoi les couleurs changent-elles à chaque rechargement à froid (`flutter run`) mais pas lors d’un Hot Reload ?

- **Rechargement à froid / redémarrage complet (`flutter run` / cold restart)** : l’application est relancée depuis zéro.
  - `GamePage` est reconstruit et crée une nouvelle instance de `Game()`.
  - Dans `Game`, le mot caché est choisi via `Word.random()` (donc **aléatoire**).
  - Résultat : si tu simules un essai (ex: `_game.guess('aback')`), l’évaluation dépend du mot caché → **couleurs différentes**.

- **Hot Reload** : Flutter injecte le nouveau code et **préserve l’état** autant que possible.
  - L’instance `Game` déjà créée reste en mémoire.
  - Le mot caché ne change pas → le résultat (les couleurs) reste le même.

#### Comment rendre le mot caché fixe pour faciliter les tests ?

Utilise le constructeur avec `seed` pour obtenir un mot déterministe, par exemple :

- `final Game _game = Game(seed: 0);`

Avec un `seed` fixe, `Word.fromSeed(seed)` choisit toujours le même mot (à partir de la liste), ce qui rend les tests et démos reproductibles.
'@

# Insert TP2 section just before the Git section
$parts = $content -split [regex]::Escape($marker), 2
$content = $parts[0].TrimEnd() + "`r`n`r`n" + $tp2 + "`r`n`r`n" + $marker + $parts[1]

Set-Content -Path $path -Value $content -NoNewline
