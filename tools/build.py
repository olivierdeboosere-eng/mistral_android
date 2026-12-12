"""Assemble MISTRAL.BAS a partir de src/game.bas, des niveaux generes
(tools/make_levels.py) et des sprites (src/patterns.bas)."""

from pathlib import Path

import make_levels

ROOT = Path(__file__).resolve().parent.parent

game = (ROOT / "src" / "game.bas").read_text(encoding="utf-8").rstrip("\n")
levels = make_levels.emit().rstrip("\n")
patterns = (ROOT / "src" / "patterns.bas").read_text(encoding="utf-8").rstrip("\n")

out = game + "\n" + levels + "\n" + patterns + "\n"
(ROOT / "MISTRAL.BAS").write_text(out, encoding="utf-8")
print(f"MISTRAL.BAS genere : {len(out.splitlines())} lignes")
