$ErrorActionPreference = 'Stop'

$path = Join-Path (Get-Location) 'README.md'
$content = Get-Content -Path $path -Raw

$marker = "## Git / GitHub (push)"
if ($content -notmatch [regex]::Escape($marker)) {
  throw "Marker section not found in README.md"
}

$tp3 = @'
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
'@

# Insert TP3 section just before the Git section
$parts = $content -split [regex]::Escape($marker), 2
$content = $parts[0].TrimEnd() + "`r`n`r`n" + $tp3 + "`r`n`r`n" + $marker + $parts[1]

Set-Content -Path $path -Value $content -NoNewline
