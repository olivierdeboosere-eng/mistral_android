"""Verifications statiques de MISTRAL.BAS :
- numeros de ligne strictement croissants
- guillemets equilibres sur chaque ligne
- blocs DATA des niveaux (4000-4499) : 5 blocs de 25 lignes de 40 caracteres
- sprites (5200+) : chaines de 8 caracteres
"""

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PATH = ROOT / "MISTRAL.BAS"

DATA_RE = re.compile(r'^\d+\s+DATA\s+(.*)$')
STR_RE = re.compile(r'"([^"]*)"')

errors = []


def err(msg):
    errors.append(msg)


def main():
    lines = PATH.read_text(encoding="utf-8").splitlines()

    nums = []
    data = {}
    for raw in lines:
        if not raw.strip():
            err("ligne vide")
            continue
        m = re.match(r"^(\d+)\s+(.*)$", raw)
        if not m:
            err(f"ligne sans numero: {raw!r}")
            continue
        nums.append(int(m.group(1)))
        if raw.count('"') % 2 != 0:
            err(f"guillemets desequilibres: {raw!r}")
        dm = DATA_RE.match(raw)
        if dm:
            strs = STR_RE.findall(dm.group(1))
            data.setdefault(int(m.group(1)), []).extend(strs)

    if nums != sorted(nums) or len(set(nums)) != len(nums):
        err("numeros de ligne non strictement croissants")

    level_lines = [n for n in nums if 4000 <= n < 4500]
    blocks = {}
    for n in level_lines:
        blocks.setdefault((n - 4000) // 100, []).append(n)
    if sorted(blocks) != [0, 1, 2, 3, 4]:
        err(f"blocs de niveaux attendus 0..4, trouves {sorted(blocks)}")
    for b, ns in blocks.items():
        if len(ns) != 25:
            err(f"niveau {b + 1}: {len(ns)} lignes au lieu de 25")
        rows = [s for n in ns for s in data.get(n, [])]
        if len(rows) != 25:
            err(f"niveau {b + 1}: {len(rows)} chaines DATA au lieu de 25")
            continue
        flat = ""
        for r in rows:
            if len(r) != 40:
                err(f"niveau {b + 1}: ligne de {len(r)} caracteres: {r!r}")
            flat += r
        if set(flat) - set(" #oESX"):
            err(f"niveau {b + 1}: caracteres invalides")
        for ch, min_count in (("S", 1), ("X", 1), ("o", 1), ("E", 1)):
            c = flat.count(ch)
            if c < min_count:
                err(f"niveau {b + 1}: {c} '{ch}' (minimum {min_count})")

    pat_lines = [n for n in nums if n >= 5200]
    count8 = 0
    for n in pat_lines:
        for s in data.get(n, []):
            if len(s) != 8:
                err(f"sprite ligne {n}: longueur {len(s)} au lieu de 8: {s!r}")
            count8 += 1
    if count8 != 72:
        err(f"nombre de sprites: {count8} au lieu de 72")

    if errors:
        for e in errors:
            print("ERREUR:", e)
        sys.exit(1)
    print(f"OK: {len(lines)} lignes, 5 niveaux valides, {count8} sprites valides")


if __name__ == "__main__":
    main()
