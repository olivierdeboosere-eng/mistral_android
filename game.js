const cv = document.getElementById("screen");
const ctx = cv.getContext("2d");
ctx.imageSmoothingEnabled = false;

const T = 8, COLS = 40, ROWS = 25, W = 320, H = 200;
const GRAV = 0.4, VMAX = 8, SPEED = 2, JUMP = -6;

let state = "title";
let level = 0, score = 0, lives = 3, hi = 0, paused = false;
let frame = 0;
let spawn = null, goal = null, cells = [], enemies = [];
const P = { x: 0, y: 0, vx: 0, vy: 0, ground: false, anim: 0, fcnt: 0 };
const keys = {};

try { hi = parseInt(localStorage.getItem("mistral_hi") || "0", 10) || 0; } catch (e) {}

let AC = null;
function beep(freq, dur, vol) {
  try {
    if (!AC) AC = new (window.AudioContext || window.webkitAudioContext)();
    const o = AC.createOscillator(), g = AC.createGain();
    o.type = "square";
    o.frequency.value = freq;
    g.gain.value = vol || 0.05;
    o.connect(g); g.connect(AC.destination);
    o.start();
    g.gain.exponentialRampToValueAtTime(0.001, AC.currentTime + dur);
    o.stop(AC.currentTime + dur);
  } catch (e) {}
}
function jingle() { beep(523, 0.1); setTimeout(() => beep(659, 0.1), 110); setTimeout(() => beep(784, 0.2), 220); }

function px(x, y, c) { ctx.fillStyle = PAL[c]; ctx.fillRect(x, y, 1, 1); }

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

function solidPx(x, y) {
  const tx = Math.floor(x / T), ty = Math.floor(y / T);
  if (tx < 0 || tx >= COLS || ty < 0 || ty >= ROWS) return true;
  return LEVELS[level][ty][tx] === "#";
}

function loadLevel(n) {
  level = n;
  cells = []; enemies = [];
  const g = LEVELS[n];
  for (let ty = 0; ty < ROWS; ty++)
    for (let tx = 0; tx < COLS; tx++) {
      const ch = g[ty][tx], x = tx * T, y = ty * T;
      if (ch === "o") cells.push({ x, y, taken: false });
      else if (ch === "X") goal = { x, y };
      else if (ch === "S") spawn = { x, y };
      else if (ch === "E") enemies.push({ x, y, dir: enemies.length % 2 ? 1 : -1, anim: 0 });
    }
  P.x = spawn.x; P.y = spawn.y; P.vx = 0; P.vy = 0; P.ground = false;
}

function startGame() {
  score = 0; lives = 3; paused = false;
  loadLevel(0);
  state = "play";
}

function step() {
  if (state !== "play" || paused) return;
  frame++;

  let dir = 0;
  if (keys["q"] || keys["arrowleft"]) dir = -1;
  if (keys["d"] || keys["arrowright"]) dir = 1;
  P.vx = dir * SPEED;
  if ((keys["z"] || keys[" "] || keys["arrowup"]) && P.ground) {
    P.vy = JUMP; P.ground = false; beep(300, 0.08);
  }

  P.vy = Math.min(P.vy + GRAV, VMAX);

  const nx = P.x + P.vx;
  const xw = P.vx > 0 ? nx + 7 : nx;
  if (!(solidPx(xw, P.y + 1) || solidPx(xw, P.y + 14))) P.x = nx; else P.vx = 0;

  P.ground = false;
  const ny = P.y + P.vy;
  if (P.vy >= 0) {
    if (solidPx(P.x + 1, ny + 15) || solidPx(P.x + 6, ny + 15)) {
      P.y = Math.floor((ny + 15) / T) * T - 16; P.vy = 0; P.ground = true;
    } else P.y = ny;
  } else {
    if (solidPx(P.x + 1, ny) || solidPx(P.x + 6, ny)) P.vy = 0; else P.y = ny;
  }

  if (P.vx !== 0 && ++P.fcnt > 5) { P.fcnt = 0; P.anim = 1 - P.anim; }

  for (const e of enemies) {
    const ox = e.x;
    e.x += e.dir;
    const fx = e.x + (e.dir > 0 ? 8 : -1);
    if (solidPx(fx, e.y + 4) || !solidPx(fx, e.y + 9)) { e.dir *= -1; e.x = ox; }
    if (frame % 10 === 0) e.anim = 1 - e.anim;
  }

  for (const c of cells) {
    if (!c.taken && Math.abs(P.x - c.x) < 8 && Math.abs(P.y - c.y) < 16) {
      c.taken = true; score += 100; beep(880, 0.06);
    }
  }

  if (Math.abs(P.x - goal.x) < 8 && Math.abs(P.y - goal.y) < 16) {
    score += 500; jingle();
    if (level + 1 >= LEVELS.length) { winGame(); } else loadLevel(level + 1);
    return;
  }

  for (const e of enemies) {
    if (Math.abs(P.x - e.x) < 8 && Math.abs(P.y - e.y) < 13) {
      lives--; beep(120, 0.3, 0.08);
      if (lives <= 0) { gameOver(); return; }
      P.x = spawn.x; P.y = spawn.y; P.vx = 0; P.vy = 0; P.ground = false;
      break;
    }
  }
}

function gameOver() {
  state = "over";
  if (score > hi) { hi = score; try { localStorage.setItem("mistral_hi", String(hi)); } catch (e) {} }
}

function winGame() {
  state = "win";
  if (score > hi) { hi = score; try { localStorage.setItem("mistral_hi", String(hi)); } catch (e) {} }
}

function draw() {
  ctx.fillStyle = PAL[0];
  ctx.fillRect(0, 0, W, H);

  if (state === "title") {
    text("MISTRAL ANDROID", 60, 60, 1, 20);
    text("UN JEU THOMSON DES ANNEES 80", 40, 100, 5, 12);
    text("5 NIVEAUX - 3 VIES", 90, 130, 1, 12);
    text("RECORD " + hi, 120, 150, 6, 12);
    text("APPUYER SUR ESPACE POUR JOUER", 40, 175, 6, 12);
    drawSprite(SPR.player1, 150, 78);
    return;
  }

  if (state === "over" || state === "win") {
    if (state === "over") {
      text("GAME OVER", 115, 90, 2, 20);
    } else {
      text("BRAVO ! NIVEAUX TERMINES", 35, 90, 5, 16);
    }
    text("SCORE : " + score, 110, 120, 1, 14);
    text("APPUYER SUR ESPACE", 90, 150, 6, 12);
    return;
  }

  const blink = Math.floor(frame / 18) % 2 === 0;
  const g = LEVELS[level];
  for (let ty = 0; ty < ROWS; ty++)
    for (let tx = 0; tx < COLS; tx++) {
      const ch = g[ty][tx], x = tx * T, y = ty * T;
      if (ch === "#") drawSprite(SPR.brick, x, y);
      else if (ch === "X") drawSprite(SPR.portal, x, y);
    }
  for (const c of cells) if (!c.taken && blink) drawSprite(SPR.cell, c.x, c.y);
  for (const e of enemies) drawSprite(e.anim ? SPR.enemy2 : SPR.enemy1, e.x, e.y);
  drawSprite(P.anim ? SPR.player2 : SPR.player1, P.x, P.y);

  text("SCORE " + score + "  VIES " + lives + "  NIV " + (level + 1) + "  REC " + hi, 2, 10, 1, 10);
  text("Q/D bouger  Z sauter  P pause", 2, 20, 8, 10);

  if (paused) text("PAUSE", 140, 100, 5, 16);
}

function loop() {
  requestAnimationFrame(loop);
  step();
  draw();
}

window.addEventListener("keydown", (e) => {
  const k = e.key.toLowerCase();
  keys[k] = true;
  if ([" ", "arrowup", "arrowdown", "arrowleft", "arrowright"].includes(k)) e.preventDefault();
  if (k === " " && (state === "title" || state === "over" || state === "win")) startGame();
  if (k === "p" && state === "play") paused = !paused;
});
window.addEventListener("keyup", (e) => { keys[e.key.toLowerCase()] = false; });

loop();
