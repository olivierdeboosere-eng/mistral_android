# Mistral Android

Un jeu de plates-formes dans l'esprit des Thomson des années 1980 : vous pilotez
un **android** qui doit ramasser les cellules d'énergie et atteindre le portail
de chaque niveau, en évitant les robots ennemis.

Deux versions :

- **Version navigateur / Mac** : `index.html` (HTML5 Canvas + JavaScript, aucune
  dépendance). Ouvrir le fichier dans un navigateur, ou l'héberger tel quel
  (GitHub Pages : *Settings > Pages > Deploy from a branch > root*).
- **Version Thomson** : `MISTRAL.BAS` pour **TO8 / TO9+** (BASIC 512), mode
  graphique `SCREEN 0` : 320×200 pixels, 16 couleurs.

Les deux versions partagent les mêmes 5 niveaux et les mêmes sprites.
- Graphismes et sprites dessinés pixel par pixel : ambiance 100 % rétro.
- Score, 3 vies, record (navigateur : sauvegardé en `localStorage`), écran titre,
  écran de victoire. Sons rétro (WebAudio dans le navigateur, `SOUND` sur Thomson).

## Fichiers

| Fichier | Rôle |
|---|---|
| `index.html` + `game.js` + `sprites.js` + `levels.js` | Version navigateur (racine = prêt pour GitHub Pages) |
| `preview.html` | Aperçu des sprites et des 5 niveaux dans le navigateur |
| `docs/sprites.png`, `docs/levels.png` | Aperçus visibles directement sur GitHub |
| `MISTRAL.BAS` | Version Thomson TO8/TO9+, prête à charger sur machine / émulateur |
| `src/game.bas` | Code principal BASIC (template, sans les données) |
| `src/patterns.bas` | Sprites BASIC (lignes `DATA` 5200+) |
| `tools/make_levels.py` | Définition des 5 niveaux (source unique, BASIC + web) |
| `tools/build.py`, `tools/check_bas.py` | Assemblage et vérification de `MISTRAL.BAS` |
| `tools/export_levels_js.py` | Exporte les niveaux vers `levels.js` |
| `tools/make_previews.py` | Régénère les PNG d'aperçu dans `docs/` |
| `tools/smoke_web.js` | Test headless du jeu web (`node tools/smoke_web.js`) |

## Lancer le jeu

**Navigateur / Mac** : ouvrir `index.html` (double-clic), ou le publier via
GitHub Pages. Aucune installation requise.

**Thomson** :

1. Récupérer `MISTRAL.BAS`.
2. Sur émulateur (**TEO**, **DCMOTO**, etc.) : choisir un TO8/TO9+, puis charger
   le fichier `.BAS` (import de texte BASIC) et taper `RUN`.
3. Sur une vraie machine avec lecteur de cassettes, recopier le listing puis
   `RUN` (ou sauvegarder sur cassette avec `CSAVE"MISTRAL"`).

## Contrôles

| Touche | Action |
|---|---|
| Touche | Action |
|---|---|
| `Q` / `D` (ou flèches gauche/droite) | déplacer l'android |
| `Z` / `ESPACE` / flèche haut | sauter |
| `P` | pause |
| `ESPACE` | démarrer / relancer |

## Règles

- Ramasser une cellule d'énergie (clignotante) : **+100 points**.
- Toucher un robot ennemi : vous perdez une vie et repartez au début du niveau.
- Atteindre le portail : **+500 points** et passage au niveau suivant.
- Après le niveau 5 : écran de victoire. 3 vies au total.

## Modifier le jeu

Les niveaux sont des grilles de 25 lignes × 40 colonnes (tuiles de 8×8 px) :

- `#` plateforme solide, `o` cellule d'énergie, `E` ennemi,
  `S` départ du joueur, `X` portail de sortie.
- Les lignes 0 et 1 sont réservées au tableau de score.

Pour éditer ou ajouter des niveaux, modifier `tools/make_levels.py`, puis :

```sh
python3 tools/build.py            # régénère MISTRAL.BAS
python3 tools/check_bas.py        # vérifie le BASIC
python3 tools/export_levels_js.py   # régénère levels.js (web)
python3 tools/make_previews.py   # régénère docs/*.png
node tools/smoke_web.js           # test headless de la version web
```
