# Mistral Android

Un jeu de plates-formes dans l'esprit des Thomson des années 1980 : vous pilotez
un **android** qui doit ramasser les cellules d'énergie et atteindre le portail
de chaque niveau, en évitant les robots ennemis.

- **Machine cible** : Thomson **TO8 / TO9+** (BASIC 512), mode graphique
  `SCREEN 0` : 320×200 pixels, 16 couleurs.
- **5 niveaux**, graphiques et sprites dessinés pixel par pixel (`PSET`), sons
  générés par `SOUND` : ambiance 100 % rétro.
- Score, 3 vies, record, écran titre, écran de victoire.

## Fichiers

| Fichier | Rôle |
|---|---|
| `MISTRAL.BAS` | Le jeu complet, prêt à charger sur la machine / l'émulateur |
| `src/game.bas` | Code principal (template, sans les données) |
| `src/patterns.bas` | Sprites (lignes `DATA` 5200+) : android, ennemi, briques, cellule, portail |
| `tools/make_levels.py` | Définition et génération des 5 niveaux (lignes `DATA` 4000+) |
| `tools/build.py` | Reassemble `MISTRAL.BAS` à partir des sources |
| `tools/check_bas.py` | Vérifications statiques (numéros de ligne, niveaux, sprites) |

## Lancer le jeu

1. Récupérer `MISTRAL.BAS`.
2. Sur émulateur (**TEO**, **DCMOTO**, etc.) : choisir un TO8/TO9+, puis charger
   le fichier `.BAS` (import de texte BASIC) et taper `RUN`.
3. Sur une vraie machine avec lecteur de cassettes, recopier le listing puis
   `RUN` (ou sauvegarder sur cassette avec `CSAVE"MISTRAL"`).

## Contrôles (clavier AZERTY Thomson)

| Touche | Action |
|---|---|
| `Q` / `D` (ou `G`) | déplacer l'android à gauche / à droite |
| `Z` (ou `ESPACE` / `H`) | sauter |
| `P` | pause |
| `ESPACE` | démarrer depuis l'écran titre |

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
python3 tools/build.py    # régénère MISTRAL.BAS
python3 tools/check_bas.py # vérifie le résultat
```
