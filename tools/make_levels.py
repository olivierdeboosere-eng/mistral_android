"""Genere les 5 niveaux de MISTRAL ANDROID sous forme de lignes DATA BASIC.

Chaque niveau est une grille de 25 lignes x 40 colonnes (tuiles de 8x8 px) :
  '#' : plateforme solide
  'o' : cellule d'energie a ramasser
  'E' : ennemi (robot)
  'S' : position de depart du joueur
  'X' : portail de sortie du niveau
Les lignes 0 et 1 sont reservees au tableau de score.
"""

W, H = 40, 25


def blank():
    return [[" "] * W for _ in range(H)]


def hline(g, x1, x2, y, ch="#"):
    for x in range(x1, x2 + 1):
        g[y][x] = ch


def put(g, x, y, ch):
    g[y][x] = ch


def cells(g, coords):
    for x, y in coords:
        put(g, x, y, "o")


def level1():
    g = blank()
    hline(g, 0, 39, 23)
    hline(g, 0, 39, 24)
    hline(g, 10, 17, 19)
    hline(g, 24, 31, 15)
    cells(g, [(12, 18), (13, 18), (26, 14), (28, 14), (5, 22), (6, 22), (33, 22)])
    put(g, 2, 22, "S")
    put(g, 37, 22, "X")
    put(g, 18, 22, "E")
    put(g, 26, 14, "E")
    return g


def level2():
    g = blank()
    hline(g, 0, 39, 23)
    hline(g, 0, 39, 24)
    hline(g, 8, 12, 20)
    hline(g, 16, 20, 17)
    hline(g, 24, 28, 14)
    hline(g, 30, 34, 11)
    hline(g, 34, 37, 8)
    cells(g, [(10, 19), (18, 16), (26, 13), (32, 10), (35, 7), (4, 22), (15, 22)])
    put(g, 2, 22, "S")
    put(g, 36, 7, "X")
    put(g, 14, 22, "E")
    put(g, 18, 16, "E")
    put(g, 26, 13, "E")
    put(g, 33, 10, "E")
    return g


def level3():
    g = blank()
    hline(g, 0, 39, 23)
    hline(g, 0, 39, 24)
    hline(g, 6, 10, 19)
    hline(g, 20, 24, 19)
    hline(g, 12, 17, 15)
    hline(g, 26, 33, 11)
    hline(g, 8, 14, 7)
    cells(g, [(8, 18), (22, 18), (14, 14), (29, 10), (11, 6), (4, 22), (17, 22), (35, 22)])
    put(g, 2, 22, "S")
    put(g, 31, 10, "X")
    put(g, 12, 22, "E")
    put(g, 33, 22, "E")
    put(g, 22, 18, "E")
    put(g, 14, 14, "E")
    put(g, 29, 10, "E")
    return g


def level4():
    g = blank()
    hline(g, 0, 39, 23)
    hline(g, 0, 39, 24)
    hline(g, 5, 9, 20)
    hline(g, 14, 18, 17)
    hline(g, 23, 27, 14)
    hline(g, 30, 35, 11)
    hline(g, 12, 16, 8)
    hline(g, 22, 30, 5)
    cells(g, [(7, 19), (16, 16), (25, 13), (32, 10), (14, 7), (27, 4), (3, 22), (20, 22), (36, 22)])
    put(g, 2, 22, "S")
    put(g, 34, 10, "X")
    put(g, 10, 22, "E")
    put(g, 16, 16, "E")
    put(g, 25, 13, "E")
    put(g, 14, 7, "E")
    put(g, 26, 4, "E")
    return g


def level5():
    g = blank()
    hline(g, 0, 39, 23)
    hline(g, 0, 39, 24)
    hline(g, 8, 14, 20)
    hline(g, 20, 26, 16)
    hline(g, 10, 16, 12)
    hline(g, 28, 34, 12)
    hline(g, 4, 9, 8)
    hline(g, 20, 25, 8)
    hline(g, 30, 36, 4)
    cells(g, [(11, 19), (23, 15), (13, 11), (31, 11), (6, 7), (22, 7), (33, 3), (4, 22), (17, 22), (36, 22)])
    put(g, 2, 22, "S")
    put(g, 35, 3, "X")
    put(g, 16, 22, "E")
    put(g, 23, 15, "E")
    put(g, 13, 11, "E")
    put(g, 31, 11, "E")
    put(g, 22, 7, "E")
    return g


LEVELS = [level1, level2, level3, level4, level5]
ALLOWED = set(" #oESX")


def validate(g, num):
    for row in g:
        assert len(row) == W, f"niveau {num}: ligne de {len(row)} colonnes"
    flat = "".join("".join(r) for r in g)
    assert set(flat) <= ALLOWED, f"niveau {num}: caracteres invalides"
    assert flat.count("S") == 1, f"niveau {num}: il faut exactement un 'S'"
    assert flat.count("X") == 1, f"niveau {num}: il faut exactement un 'X'"
    assert flat.count("o") >= 1, f"niveau {num}: il faut au moins une cellule"
    assert flat.count("E") >= 1, f"niveau {num}: il faut au moins un ennemi"


def emit():
    lines = []
    for i, fn in enumerate(LEVELS):
        g = fn()
        validate(g, i + 1)
        base = 4000 + i * 100
        for y, row in enumerate(g):
            lines.append(f'{base + y} DATA "{"".join(row)}"')
    return "\n".join(lines) + "\n"


if __name__ == "__main__":
    print(emit(), end="")
