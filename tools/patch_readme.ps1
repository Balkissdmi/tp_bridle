$ErrorActionPreference = 'Stop'

$path = Join-Path (Get-Location) 'README.md'

$readme = @'
# TP Widgets Flutter — Tile Wordle (Bulls & Cows)

Ce projet correspond au TP où l’on construit **pas à pas** le widget `Tile` d’un jeu de type **Wordle / Bulls & Cows**.
Un `Tile` représente **une case carrée** affichant une lettre, dont la couleur dépend du résultat de la devinette.

- **Vert** : `HitType.hit` (bonne lettre, bonne position)
- **Jaune** : `HitType.partial` (bonne lettre, mauvaise position)
- **Gris** : `HitType.miss` (lettre absente)
- **Blanc** : cas par défaut (`HitType.none`, etc.)

## Prérequis

- Flutter installé (`flutter --version`)
- Un émulateur Android / iOS ou un appareil physique

## Lancer l’application

Depuis la racine du projet :

```bash
flutter pub get
flutter run
```

## Structure du projet

- `lib/game.dart`
  - Logique métier (état du jeu, mots, matching)
  - Contient notamment l’enum `HitType` et les classes `Game` / `Word`
  - **Non modifié** dans ce TP (on se concentre sur l’UI)
- `lib/main.dart`
  - Contient `MainApp` (UI minimale) et le widget `Tile`
  - Affiche un exemple : `Tile('A', HitType.hit)`

## Widget `Tile` (ce qui a été implémenté)

Le widget `Tile` est un `StatelessWidget` paramétré par :

- `letter` : la lettre à afficher (`String`)
- `hitType` : le résultat (`HitType`) utilisé pour choisir la couleur

Implémentation :

- Dimension fixe `60x60`
- Bordure gris clair via `BoxDecoration(border: ...)`
- Couleur de fond conditionnelle avec une **switch expression** (Dart 3+)
- Lettre centrée : `Container > Center > Text`
- Style via `Theme.of(context).textTheme.titleLarge`

## Rappels (notions vues dans le TP)

- Création d’un `StatelessWidget` personnalisé (`Tile`)
- Constructeur qui rend le widget réutilisable (`letter`, `hitType`)
- Stylisation avec `Container` (`width`, `height`) et `BoxDecoration` (`border`, `color`)
- Affichage conditionnel via `switch` (Dart 3+)
- Imbrication de widgets dans l’arbre : `Container > Center > Text`
- Accès au thème Material via `Theme.of(context)`

## Questions de réflexion — Réponses

### 1) Comment aligner les Tile verticalement avec `Column` ?

Pour aligner des `Tile` **verticalement**, tu remplaces `Row(children: ...)` par :

- `Column(children: [...])`

Et tu peux contrôler l’alignement avec :

- `mainAxisAlignment` (axe principal = vertical dans une `Column`)
- `crossAxisAlignment` (axe secondaire = horizontal dans une `Column`)

Cas Wordle (grille) :

- Une `Column` pour empiler les **rangées**
- Chaque rangée est une `Row` qui contient 5 `Tile`

### 2) Comment extraire les données de la rangée depuis le jeu (classe `Game`) ?

La classe `Game` expose :

- `game.guesses` : une liste (vue non-modifiable) de `Word`
- `game.activeIndex` : l’index de la rangée active (celle en cours)
- `game.previousGuess` : la dernière rangée non vide

Une rangée (un `Word`) est **itérable** sur ses lettres (type `Letter` = `{char, type}`), donc côté UI tu peux :

- prendre une rangée : `final row = game.guesses[rowIndex];`
- générer 5 `Tile` à partir des lettres du `Word`
  - `letter.char` → la lettre
  - `letter.type` → le `HitType` (couleur)

En pratique, l’UI boucle sur `game.guesses` (toutes les rangées), et pour chaque rangée construit une `Row` de 5 `Tile`.

### 3) Que se passe-t-il si vous remplacez `Row` par `Column` ?

- **Dans `Row`** : les enfants sont disposés **horizontalement** (gauche → droite).
- **Dans `Column`** : les enfants sont disposés **verticalement** (haut → bas).

Donc si tu remplaces la `Row` qui représente une rangée de 5 lettres par une `Column`, tu obtiens :

- une “colonne” de 5 cases empilées
- ce n’est plus une rangée Wordle classique

Attention aussi aux contraintes : une grande `Column` peut provoquer un **overflow** si ça dépasse la hauteur de l’écran. Dans ce cas, on utilise `SingleChildScrollView` ou `ListView`.

## Git / GitHub (push)

Ce projet n’est pas encore initialisé en dépôt Git. Pour le publier sur GitHub :

```bash
git init
git add .
git commit -m "TP Flutter: widget Tile + game.dart"
```

Puis sur GitHub :

- créer un repo (ex: `tp_widgets`)
- récupérer l’URL (HTTPS ou SSH)

Et ensuite :

```bash
git branch -M main
git remote add origin <URL_DU_REPO>
git push -u origin main
```
'@

Set-Content -Path $path -Value $readme -NoNewline
