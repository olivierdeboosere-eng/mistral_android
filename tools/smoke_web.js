// Test headless de game.js : stub DOM minimal, on simule des frames et des touches.
const fs = require("fs");
const vm = require("vm");
const path = require("path");

const root = path.join(__dirname, "..");
const src = ["sprites.js", "levels.js", "game.js"]
  .map((f) => fs.readFileSync(path.join(root, f), "utf8"))
  .join("\n");

const listeners = {};
let raf = null;
const ctxStub = {
  fillRect() {}, fillText() {},
  fillStyle: null, font: null, imageSmoothingEnabled: false,
};
const sandbox = {
  console,
  setTimeout,
  localStorage: { getItem: () => null, setItem: () => {} },
  requestAnimationFrame: (f) => { raf = f; },
  window: null,
  document: { getElementById: () => ({ getContext: () => ctxStub }) },
};
sandbox.window = {
  addEventListener: (t, f) => { (listeners[t] = listeners[t] || []).push(f); },
};
sandbox.globalThis = sandbox;
vm.createContext(sandbox);

const epilogue = `
;globalThis.__t = {
  get state() { return state; },
  get score() { return score; },
  get lives() { return lives; },
  set lives(v) { lives = v; },
  get level() { return level; },
  P, keys,
  get cells() { return cells; },
  get enemies() { return enemies; },
  get spawn() { return spawn; },
  get goal() { return goal; },
};
`;
vm.runInContext(src + epilogue, sandbox);

const t = sandbox.__t;
const key = (k, down) =>
  (listeners[down ? "keydown" : "keyup"] || []).forEach((f) => f({ key: k, preventDefault() {} }));
const frames = (n) => { for (let i = 0; i < n; i++) { const f = raf; raf = null; f(); } };

let fails = 0;
const check = (name, cond) => {
  console.log((cond ? "OK  " : "ECHEC") + " " + name);
  if (!cond) fails++;
};

check("etat initial = title", t.state === "title");
key(" ", true); key(" ", false);
check("espace demarre la partie", t.state === "play" && t.level === 0);

const x0 = t.P.x;
key("d", true);
frames(30);
key("d", false);
check("le joueur avance a droite (x=" + t.P.x + " > " + x0 + ")", t.P.x > x0);

key("z", true);
frames(3);
key("z", false);
check("le saut decolle le joueur", t.P.vy < 0 || t.P.y < 22 * 8);
frames(120);
check("le joueur retombe (solide)", t.P.ground === true);

t.P.x = t.goal.x; t.P.y = t.goal.y;
frames(2);
check("portail -> niveau suivant", t.level === 1 && t.score >= 500);

t.P.x = t.enemies[0].x; t.P.y = t.enemies[0].y;
frames(2);
check("ennemi -> perte d'une vie", t.lives === 2);

t.lives = 1;
t.P.x = t.enemies[0].x; t.P.y = t.enemies[0].y;
frames(2);
check("plus de vies -> game over", t.state === "over");

key(" ", true); key(" ", false);
check("espace relance depuis game over", t.state === "play" && t.score === 0 && t.lives === 3);

if (fails) { console.log(fails + " test(s) en echec"); process.exit(1); }
console.log("Tous les tests headless passent.");
