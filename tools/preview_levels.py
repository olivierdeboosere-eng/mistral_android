"""Affiche les 5 niveaux en ASCII dans le terminal."""

import make_levels

for i, fn in enumerate(make_levels.LEVELS):
    print(f"--- NIVEAU {i + 1} ---")
    for row in fn():
        print("".join(row))
