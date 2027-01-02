// Rebuilds the published (comment-stripped) Lua files in the GitHub repo folder.
// Source of truth stays in OJBS-OPENCODE; run this then commit + push the repo.
import { readFileSync, writeFileSync, mkdirSync } from "node:fs";
import { dirname, join } from "node:path";

const SRC_DIR = "C:/Users/lollygags/Downloads/OJBS-OPENCODE";
const REPO_DIR = "C:/Users/lollygags/Downloads/lunarium-roblox-luas";

const files = {
  "hub.lua": "lunarium.hub.luau",
  "games/gakuran.lua": "lunarium.gakuran.luau",
  "games/rivals.lua": "lunarium.rivals.luau",
  "games/killstreak.lua": "lunarium.killstreak.luau",
  "games/sabersim.lua": "lunarium.sabersim.luau",
  "games/fisch.lua": "lunarium.space.luau",
  "games/knifeforanimals.lua": "lunarium.knifeanimals.luau",
  "games/stealanegg.lua": "lunarium.stealanegg.luau",
  "games/snipeforanime.lua": "lunarium.snipeforanime.luau",
  "games/dragazombie.lua": "lunarium.dragazombie.luau",
  "games/counterduels.lua": "lunarium.counterduels.luau",
  "games/ascendia.lua": "lunarium.ascendia.luau",
  "games/flashpoint.lua": "lunarium.flashpoint.luau",
  "games/beeswarm.lua": "lunarium.beeswarm.luau",
  "games/grandpa_horseshoe_esp.lua": "fisch-grandpa-crab-esp/grandpa_horseshoe_esp.luau",
};

function stripLuaComments(src) {
  const n = src.length;
  let out = "";
  let i = 0;
  const longBracketLevel = (pos) => {
    if (src[pos] !== "[") return -1;
    let j = pos + 1;
    let level = 0;
    while (j < n && src[j] === "=") { level++; j++; }
    return j < n && src[j] === "[" ? level : -1;
  };
  const skipLongBracket = (pos, level) => {
    const close = "]" + "=".repeat(level) + "]";
    const idx = src.indexOf(close, pos + 2 + level);
    return idx === -1 ? n : idx + close.length;
  };
  while (i < n) {
    const c = src[i];
    if (c === '"' || c === "'" || c === "`") {
      out += c;
      i++;
      while (i < n) {
        const ch = src[i];
        out += ch;
        i++;
        if (ch === "\\") { if (i < n) { out += src[i]; i++; } continue; }
        if (ch === c || ch === "\n") break;
      }
      continue;
    }
    if (c === "[") {
      const lvl = longBracketLevel(i);
      if (lvl >= 0) {
        const end = skipLongBracket(i, lvl);
        out += src.slice(i, end);
        i = end;
        continue;
      }
    }
    if (c === "-" && src[i + 1] === "-") {
      const lvl = longBracketLevel(i + 2);
      if (lvl >= 0) {
        const end = skipLongBracket(i + 2, lvl);
        const newlines = (src.slice(i, end).match(/\n/g) || []).length;
        out += "\n".repeat(newlines);
        i = end;
      } else {
        let j = i + 2;
        while (j < n && src[j] !== "\n") j++;
        i = j;
      }
      continue;
    }
    out += c;
    i++;
  }
  return out.replace(/^\s*\n/, "");
}

for (const [outRel, srcName] of Object.entries(files)) {
  const raw = readFileSync(join(SRC_DIR, srcName), "utf8");
  const clean = stripLuaComments(raw);
  const dest = join(REPO_DIR, outRel);
  mkdirSync(dirname(dest), { recursive: true });
  writeFileSync(dest, clean, "utf8");
  console.log(outRel.padEnd(24), clean.length, "chars");
}
