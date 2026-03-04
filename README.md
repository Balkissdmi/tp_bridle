# TP Widgets Flutter — Tile Wordle (Bulls & Cows)

Ce projet correspond au TP où l’on construit **pas à pas** le widget `Tile` d’un jeu de type **Wordle / Bulls & Cows**.
Un `Tile` représente **une case carrée** affichant une lettre, dont la couleur dépend du résultat de la devinette.

- **Vert** : `HitType.hit` (bonne lettre, bonne position)
- **Jaune** : `HitType.partial` (bonne lettre, mauvaise position)
- **Gris** : `HitType.miss` (lettre absente)
- **Blanc** : cas par défaut (`HitType.none`, etc.)

## Captures d’écran

![bravo_tp_state](images/screenchoots/bravo_tp_state.png)

![perdu_tp_state](images/screenchoots/perdu_tp_state.png)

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

## Travail du 3ᵉ TP — Flutter DevTools (Birdle)

Ce TP ne demande pas de changement permanent dans le code final : il sert à **explorer Flutter DevTools** sur l’application Birdle construite dans les TP1/TP2.

### Objectifs

- Comprendre l’**arbre des widgets** via le *Flutter Inspector*
- Tester des changements “en live” via le *Property Editor* (sans modifier le code source)
- Provoquer puis diagnostiquer une erreur classique : **contraintes non bornées** (unbounded constraints)

### 1) Lancer l’app et ouvrir DevTools

- Lancer l’app en debug :

```bash
flutter run
```

- Ouvrir DevTools (dans un autre terminal) :

```bash
dart devtools
```

- Copier l’URL de connexion affichée par `flutter run` et la coller dans DevTools.

Observations à noter :

- Combien d’onglets DevTools sont disponibles ?
- Quel onglet est actif par défaut au premier lancement ?

### 2) Explorer l’arbre des widgets (Flutter Inspector)

Dans l’onglet **Flutter Inspector** :

- Trouver `MaterialApp` à la racine
- Déplier jusqu’à `Scaffold` (doit montrer les branches `appBar` et `body`)
- Naviguer jusqu’à `GamePage`, puis jusqu’à un `Tile`
- Utiliser **Select Widget Mode** (icône curseur) et cliquer sur une tuile dans l’app

Questions :

- Combien de widgets `Tile` vois-tu dans l’arbre ? (Normalement 25 pour une grille 5×5)
- Quel est le parent direct du `Column` de `GamePage` ?
- Combien de `Row` y a-t-il dans la branche `GamePage` ?

### 3) Modifier des propriétés avec le Property Editor

- Sélectionner le `Container` dans un `Tile`
  - Modifier `width` de 60 → 80 et observer l’effet immédiat
  - Vérifier `decoration` → `BoxDecoration` → `color`

Points importants :

- Les modifications du *Property Editor* sont **temporaires** : elles s’appliquent uniquement à l’instance en cours d’exécution.
- Après un **hot reload**, elles peuvent être perdues.

Questions :

- Que se passe-t-il si tu fais un hot reload après avoir modifié `width` ?
- Pourquoi ces modifications ne persistent-elles pas dans le code ?
  - Parce que DevTools change les valeurs dans l’instance runtime, **pas** dans les fichiers `.dart`.

### 4) Erreur de contraintes non bornées (ListView dans Column)

#### Étape A — Provoquer l’erreur (temporairement)

Idée : mettre un `ListView` dans une `Column` sans contrainte de hauteur → Flutter ne sait pas quelle hauteur donner à la liste.
Cela produit typiquement une erreur du style :

- `Vertical viewport was given unbounded height`

#### Étape B — Diagnostiquer

Dans le Flutter Inspector :

- Repérer le `ListView` signalé en erreur
- Observer les contraintes : hauteur maximale **infinie** (∞ / `double.infinity`)
- Remonter dans l’arbre : la `Column` laisse passer une contrainte de hauteur non bornée

#### Étape C — Corriger (explication)

- **Solution 1 : `shrinkWrap: true`**
  - Le `ListView` calcule sa hauteur en fonction de ses enfants.
  - Fonctionne, mais coûteux en perf (désactive une partie du rendu lazy).

- **Solution 2 : contraindre explicitement**
  - Envelopper dans un `SizedBox(height: ...)` pour donner une hauteur finie.

- **Solution 3 (recommandée ici)**
  - Revenir au code sans `ListView`.
  - Dans Birdle, on a une liste fixe (5 lignes), donc pas besoin de scroll.

### 5) Exercice libre — pistes de réponse

- **A : nombre total de widgets**
  - Il est largement supérieur à ce que tu as écrit, car `MaterialApp`/`Scaffold` créent beaucoup de widgets internes.

- **B : taille rendue du `Column` de `GamePage`**
  - Dans l’inspector, afficher la *rendered size* du widget sélectionné.

- **C : couleur de fond du `Scaffold`**
  - Modifier la propriété de fond (ex: `backgroundColor`) au niveau du `Scaffold` via le Property Editor.

- **D : imbriquer deux `Column`**
  - Deux `Column` imbriquées ne provoquent pas forcément une erreur.
  - Les erreurs apparaissent surtout quand un widget demande une taille infinie dans un axe (ex: `Expanded` mal placé, `ListView`/`SingleChildScrollView` dans une `Column` sans contrainte, etc.).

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

## Travail du TP — StatefulWidget et `setState()` (Birdle jouable)

Objectif : convertir `GamePage` en `StatefulWidget` et appeler `setState()` pour que chaque devinette mette à jour la grille.

### Pourquoi `GamePage` doit devenir Stateful

- `GamePage` affiche une **grille** construite depuis `_game.guesses`.
- Quand on appelle `_game.guess(guess)`, l’état interne du jeu change **en mémoire**.
- Sans `setState()`, Flutter n’est pas notifié qu’il doit reconstruire : la grille reste figée.

### Ce qui a été fait dans le code

- `GamePage` a été converti en `StatefulWidget`.
- `_game.guess(guess)` est appelé **dans** `setState(() { ... })`.
- Un message de fin de partie est affiché quand `_game.didWin` ou `_game.didLose`.
- `GuessInput` est désactivé quand la partie est terminée (`enabled: false`).

### Questions de réflexion — Réponses

#### 1) Ce widget `Text` conditionnel est-il affiché dans le premier `build()` ? Pourquoi ?

- **Non**, au premier `build()` la partie vient de commencer : `_game.didWin == false` et `_game.didLose == false`.
- La condition `if (_game.didWin || _game.didLose)` n’est donc pas satisfaite, Flutter ne crée pas ce widget.

#### 2) Où ce widget apparaît-il dans l’arbre des widgets (DevTools) ?

- Il apparaît **dans la branche de `GamePage`**, à l’intérieur de la `Column` qui contient la grille et l’input.
- Concrètement : `MaterialApp → Scaffold → body → GamePage → Column → Text` (le `Text` est ajouté après `GuessInput`).

#### 3) Comment désactiver `GuessInput` une fois la partie terminée ?

- Passer un booléen `enabled: !(_game.didWin || _game.didLose)` à `GuessInput`.
- Dans `GuessInput` :
  - mettre `TextField(enabled: widget.enabled)`
  - mettre `FilledButton(onPressed: widget.enabled ? _onSubmit : null)`
  - ignorer `_onSubmit()` si `enabled == false`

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