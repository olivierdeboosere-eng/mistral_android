"""Exporte les 5 niveaux (tools/make_levels.py) vers levels.js pour le navigateur."""

from pathlib import Path

import make_levels

ROOT = Path(__file__).resolve().parent.parent

lines = ["const LEVELS = ["]
for i, fn in enumerate(make_levels.LEVELS):
    g = fn()
    make_levels.validate(g, i + 1)
    lines.append("  [")
    for row in g:
        lines.append('    "' + "".join(row) + '",')
    lines.append("  ],")
lines.append("];")

(ROOT / "levels.js").write_text("\n".join(lines) + "\n", encoding="utf-8")
print(f"levels.js genere : {len(make_levels.LEVELS)} niveaux")
