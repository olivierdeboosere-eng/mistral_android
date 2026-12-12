const cv = document.getElementById("screen");
const ctx = cv.getContext("2d");
ctx.imageSmoothingEnabled = false;

const T = 8, COLS = 40, ROWS = 25, W = 320, H = 200;

let state = "title";
let level = 0;
let spawn = null, goal = null, cells = [], enemies = [];

function px(x, y, c) {
  ctx.fillStyle = PAL[c];
  ctx.fillRect(x, y, 1, 1);
}

function drawSprite(rows, x, y) {
  for (let j = 0; j < rows.length; j++)
    for (let i = 0; i < rows[j].length; i++) {
      const ch = rows[j][i];
      if (ch !== " ") px(x + i, y + j, parseInt(ch, 10));
    }
}

function text(s, x, y, c, size) {
  ctx.fillStyle = PAL[c];
  ctx.font = "bold " + size + 'px "Courier New", monospace';
  ctx.fillText(s, x, y);
}

function renderLevel(n) {
  ctx.fillStyle = PAL[0];
  ctx.fillRect(0, 0, W, H);
  cells = []; enemies = [];
  const g = LEVELS[n];
  for (let ty = 0; ty < ROWS; ty++)
    for (let tx = 0; tx < COLS; tx++) {
      const ch = g[ty][tx], x = tx * T, y = ty * T;
      if (ch === "#") drawSprite(SPR.brick, x, y);
      else if (ch === "o") { cells.push({ x, y, taken: false }); drawSprite(SPR.cell, x, y); }
      else if (ch === "X") { goal = { x, y }; drawSprite(SPR.portal, x, y); }
      else if (ch === "S") spawn = { x, y };
      else if (ch === "E") enemies.push({ x, y, dir: enemies.length % 2 ? 1 : -1 });
    }
}

function title() {
  ctx.fillStyle = PAL[0];
  ctx.fillRect(0, 0, W, H);
  text("MISTRAL ANDROID", 60, 60, 1, 20);
  text("UN JEU THOMSON DES ANNEES 80", 40, 100, 5, 12);
  text("5 NIVEAUX - 3 VIES", 90, 130, 1, 12);
  text("APPUYER SUR ESPACE POUR JOUER", 40, 170, 6, 12);
  drawSprite(SPR.player1, 150, 78);
}

window.addEventListener("keydown", (e) => {
  if (state === "title" && e.key === " ") {
    state = "play";
    renderLevel(level);
  }
  if ([" ", "ArrowUp", "ArrowDown", "ArrowLeft", "ArrowRight"].includes(e.key))
    e.preventDefault();
});

title();
