// Generates the GitBook-style documentation site into docs/ from markdown sources.
// Usage (from repo root): node dev/site/build_docs.mjs
import { readFileSync, writeFileSync, mkdirSync, existsSync } from "node:fs";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";
import { createHash } from "node:crypto";

const __dirname = dirname(fileURLToPath(import.meta.url));
const ROOT = resolve(__dirname, "../..");
const DOCS = join(ROOT, "docs");
const CONTENT = join(__dirname, "content");
const SITE_URL = "https://mixutin.github.io/lunarium-roblox-luas/";
const TODAY = "2027-01-01";

const SECTIONS = [
  {
    name: "Getting started",
    pages: [
      { slug: "", file: "home.md", title: "Home", nav: "Introduction", desc: "Free, open-source Roblox scripts hub with docs: Knife For Animals, Fisch, Steal An Egg, Gakuran, Rivals, Killstreak, Saber Simulator and Snipe For Anime. 0BSD — free to copy." },
    ],
  },
  {
    name: "Scripts",
    pages: [
      { slug: "knifeforanimals", file: "knifeforanimals.md", title: "Knife For Animals", nav: "Knife For Animals", desc: "Free Knife For Animals script: auto farm with rarity + $/s notifications, skips animations, auto train, auto equip best, auto sell bad pets from inventory to clear backpack space (v1.1.0), auto buy knives, auto upgrades and a full AFK loop.", script: "games/knifeforanimals.lua" },
      { slug: "fisch/roadmap", file: "fisch-roadmap.md", title: "Fisch roadmap", nav: "Fisch roadmap", desc: "Fisch script roadmap: planned hunt engine, weather and totem orchestrator, bestiary solver, shop scanner, Keeper/enchant automation, relic farm, NPC/location teleports and more." },
      { slug: "fisch", file: "fisch.md", title: "Fisch", nav: "Fisch", desc: "Free Fisch script: Auto Fish, Money Farm, Grandpa Crab ESP + harpoon, Rods tab with Forgotten Fang auto-get, Tryhard Rod auto-get (RoRed's quests, saved fishing spot, Hasty + Tryhard enchanting, Megalodon Hunt), Heaven's Rod, Apollo, Nuke auto-balance on by default, and temporary New Years 2027 helpers Auto Tube Hunt + Auto Catch New Year Nessie (v1.9.0, removed after January 9, 2027).", script: "games/fisch.lua" },
      { slug: "gakuran", file: "gakuran.md", title: "Gakuran", nav: "Gakuran", desc: "Free Gakuran script: ESP, Auto Parry, Rage Parry, Auto Evade, anti-stun, Auto Attack, Target Rage orbit, lock-on, retreat & return, revive, fly.", script: "games/gakuran.lua" },
      { slug: "rivals", file: "rivals.md", title: "Rivals", nav: "Rivals", desc: "Free Rivals script: ESP, silent aim, auto shoot, wallbang, Anti-Katana, gun mods, auto respawn, presets.", script: "games/rivals.lua" },
      { slug: "killstreak", file: "killstreak.md", title: "Killstreak", nav: "Killstreak", desc: "Free Killstreak script: ESP, aim assist, silent aim, rage tools and presets.", script: "games/killstreak.lua" },
      { slug: "sabersim", file: "sabersim.md", title: "Saber Simulator", nav: "Saber Simulator", desc: "Free Saber Simulator script: auto swing, auto sell, instant sell.", script: "games/sabersim.lua" },
      { slug: "stealanegg", file: "stealanegg.md", title: "Steal An Egg", nav: "Steal An Egg", desc: "Free Steal An Egg script: Auto Steal best egg, Ground Glide + Speed Boost, Auto Treadmill Speed Power, Auto Place & Hatch, Auto Equip Best, trails, upgrades and full AFK loop.", script: "games/stealanegg.lua" },
      { slug: "snipeforanime", file: "snipeforanime.md", title: "Snipe For Anime", nav: "Snipe For Anime", desc: "Free Snipe For Anime script: Auto Snipe, Auto Train with x2 tap boost, Auto Equip Best, dummy/stand/gun upgrades, Lucky Wheel, Auto Tutorial and full AFK loop with training and sniping times.", script: "games/snipeforanime.lua" },
      { slug: "dragazombie", file: "dragazombie.md", title: "Drag a Zombie Home", nav: "Drag a Zombie Home", desc: "Free Drag a Zombie Home script: Zombie ESP, Auto Fight with guard parry, weapon abilities and crit finishers, drag KO'd zombies home, smart pen replacement, auto collect money, automatic pen slot and skill upgrades, heart auto-click and full AFK loop.", script: "games/dragazombie.lua" },
      { slug: "counterduels", file: "counterduels.md", title: "Counter Duels", nav: "Counter Duels", desc: "Free Counter Duels script (work in progress): Player ESP with custom colours, name tags, chams and floating particles, silent aim with FOV circle (Head / Torso / Closest), visible-only auto shoot, recoil control, third person, spinbot, pitch down anti-aim, no flash, night mode, kill effects and HvH / Semi Legit / Legit presets.", script: "games/counterduels.lua" },
      { slug: "ascendia", file: "ascendia.md", title: "Ascendia Online", nav: "Ascendia Online", desc: "Free Ascendia Online script: Auto Quests with a searchable picker of every repeatable quest and miniboss quest in the game, auto minibosses (Lazy, Kodo, Butcher, Moonfang...), auto dodge that teleports out of attack rings and back in, auto open chests, and teleport to NPCs like Lazy Dave, quest boards and beacons.", script: "games/ascendia.lua" },
      { slug: "flashpoint", file: "flashpoint.md", title: "Flashpoint", nav: "Flashpoint", desc: "Free Flashpoint script: full autofarm (defeats mission NPCs - crimes, Thugs, Snipers, Runners, Speed Dampeners, auto claims daily & weekly quests, redeems the daily reward) and auto spends skill points + rebirth tokens balanced across upgrades.", script: "games/flashpoint.lua" },
      { slug: "beeswarm", file: "beeswarm.md", title: "Bee Swarm Simulator", nav: "Bee Swarm Simulator", desc: "Free Bee Swarm Simulator script: Auto Claim Hive - finds an unclaimed hive in the Hive Hub, moves to its spawn point and claims it with the game's own ClaimHive event, with a live readout of every hive and its owner.", script: "games/beeswarm.lua" },
    ],
  },
  {
    name: "Development",
    pages: [
      { slug: "dev", file: "dev.md", title: "How we make the scripts", nav: "How we make the scripts", desc: "How Lunarium scripts are researched, built, styled with top scrollable WindUI tabs, published comment-free to GitHub raw and tested on Project Frost and Volt." },
      { slug: "dev/decompiling", file: "decompiling.md", title: "Decompilation guide", nav: "Decompiling games", desc: "How we dump client scripts with getscriptbytecode, batch decompile Luau bytecode and verify remotes live for documentation and learning." },
      { slug: "dev/decompiled", file: "decompiled.md", title: "Decompiled game docs", nav: "Decompiled game docs", desc: "Technical documentation from decompilation and live research: Knife For Animals, Fisch, Steal An Egg and Gakuran mechanics, remote payloads, anti-cheat notes and timings." },
      { slug: "dev/decompiled/knifeforanimals", file: "decompiled-knifeforanimals.md", title: "Knife For Animals — technical notes", nav: "Knife For Animals internals", desc: "Knife For Animals remote interfaces, CatchResult payload, throw protocol, treadmill offers, upgrades, pet equipment and data snapshot documented." },
      { slug: "dev/decompiled/fisch", file: "decompiled-fisch.md", title: "Fisch — technical notes", nav: "Fisch internals", desc: "Fisch technical notes: fishing rod states, inventory and SellAll, Nuke minigame math, Rod of the Forgotten Fang recipe and drop pool, WindUI layout internals." },
      { slug: "dev/decompiled/gakuran", file: "decompiled-gakuran.md", title: "Gakuran — technical notes", nav: "Gakuran internals", desc: "Gakuran combat model notes: victim-confirmed hits, BlockAck, CombatActionToken lockout, parry window, evade i-frames and automation design." },
      { slug: "dev/decompiled/stealanegg", file: "decompiled-stealanegg.md", title: "Steal An Egg — technical notes", nav: "Steal An Egg internals", desc: "Steal An Egg remote map, egg lifecycle, guard escape math, Speed Power treadmill formulas, anti-cheat movement tests (ground glide vs flying) and the WindUI duplicate-menu fix." },
      { slug: "dev/decompiled/snipeforanime", file: "decompiled-snipeforanime.md", title: "Snipe For Anime - technical notes", nav: "Snipe For Anime internals", desc: "Snipe For Anime technical notes: Act action map, Shoot RemoteFunction payload, enterScope zone requirement, lane reach math, training phases, TapBubble x2 tap boost, Lucky Wheel and tutorial states." },
      { slug: "dev/decompiled/ascendia", file: "decompiled-ascendia.md", title: "Ascendia Online - technical notes", nav: "Ascendia Online internals", desc: "Ascendia Online technical notes: 1,880 client scripts, NetRay request protocol, Quests_RF take/abandon/pin payloads, offer RNG, miniboss hour offers, quest chests, weapon and skill requests, Dodge request and IFrames, AttackRing telegraphs, AutoM1/AutoSkills AutoFarm, Settings controller and mob structure." },
      { slug: "dev/tools", file: "tools.md", title: "Tools & probes", nav: "Tools & probes", desc: "Open-source Lunarium development tools: publish_github.mjs, dumper.lua, volt_dump_scripts.luau, batch_decompile.py and research probes." },
      { slug: "dev/skills", file: "skills.md", title: "OpenCode skills", nav: "OpenCode skills", desc: "Our OpenCode AI agent skills for Volt and Roblox script development, published under 0BSD so you can make AI scripts too." },
    ],
  },
  {
    name: "Blog",
    pages: [
      { slug: "blog/frost-beta", file: "blog-frost-beta.md", title: "Testing the Project Frost beta - it's going to be a lot of fun if it keeps adding dev features", nav: "Testing the Frost beta", desc: "Testing the Project Frost beta for Lunarium development: it gets updates about a week earlier than stable, what Frost already makes fun, and the dev features I hope it adds.", date: "2027-01-02" },
      { slug: "blog/drag-a-zombie-home-ban", file: "blog-drag-a-zombie-home-ban.md", title: "Drag a Zombie Home: pretty sure I got manually banned - will test private servers later", nav: "Drag a Zombie Home ban update", desc: "Update on the Drag a Zombie Home ban: looks like a manual ban, testing paused, and the plan to check whether the game supports private servers for safer testing.", date: "2027-01-02" },
      { slug: "blog/switching-to-frost", file: "blog-switching-to-frost.md", title: "I switched from Volt to Frost - so the scripts work better on free executors", nav: "Switching to Frost", desc: "Why Lunarium development moved from Volt to Project Frost: better compatibility with free executors, live client testing, and writing scripts against the lowest common denominator.", date: "2027-01-02" },
      { slug: "blog/counter-duels-fun", file: "blog-counter-duels-fun.md", title: "Counter Duels with the hub script is honestly really fun", nav: "Counter Duels is really fun", desc: "A quick, casual post about why the Counter Duels script is so much fun to play: silent aim, kill effects, night mode, ESP with chams and floating particles, ranked bot duels and the HvH / Semi Legit / Legit presets.", date: "2027-01-02" },
      { slug: "blog/counter-duels", file: "blog-counter-duels.md", title: "Counter Duels: building an HvH-style hub script (work in progress)", nav: "Counter Duels build log", desc: "Build log for the Counter Duels script: Player ESP on parked bodies, silent aim, recoil control, spinbot anti-aim, night mode, kill effects and HvH / Semi Legit / Legit presets - still a work in progress.", date: "2027-01-02" },
      { slug: "blog/drag-a-zombie-home", file: "blog-drag-a-zombie-home.md", title: "Drag a Zombie Home: building the hub script until a ban interrupted testing", nav: "Drag a Zombie Home build log", desc: "Build log for the Drag a Zombie Home script: Zombie ESP, safe Auto Fight with guard parry, weapon abilities, drag home, smart pen replacement, auto collect money, automatic upgrades, heart auto-click - and how live testing was interrupted by a ban." },
      { slug: "blog/automating-all-of-fisch", file: "blog-automating-all-of-fisch.md", title: "Automating all of Fisch so I never have to play to get good", nav: "Automating all of Fisch", desc: "Progress log on automating the entirety of Fisch: Auto Fish, Money Farm, Keeper Warden and Keepers Altar ritual, Tryhard Rod enchanting, watchers and the roadmap to a hub that plays Fisch for you." },
      { slug: "blog/fisch-new-years-2027", file: "blog-fisch-new-years-2027.md", title: "Fisch New Years 2027 update - Boomer's supplies, Launch Tubes and Auto New Year Nessie", nav: "Fisch New Years 2027 guide", desc: "Fisch New Years 2027 guide: get the Gunpowder Pouch at Roslit Bay, Fuse Spool at Sunstone Island and Shell Casings at Terrapin Island for The Workshop Accident, find all 6 Launch Tube locations for Tube Hunt with Auto Tube Hunt (v1.7.0), and auto catch New Year Nessie with v1.8.0 (Boomer turn-in, Truffle Worm, Celebration buff). Includes the temporary event feature removal checklist for after January 9, 2027 17:00 UTC." },
      { slug: "blog", file: "blog.md", title: "Blog — how we made everything", nav: "How we made the hub", desc: "How we built the Lunarium Roblox script hub: WindUI top tabs, Fisch nuke math, Knife For Animals research, decompilation pipeline, open-source tools and skills." },
    ],
  },
  {
    name: "Community",
    pages: [
      { slug: "board", file: "board.md", title: "Requests & suggestions board", nav: "Requests & suggestions", desc: "Send game requests and feature suggestions to the Lunarium board, powered by GitHub Issues. Vote with 👍, comment and follow status labels." },
    ],
  },
  {
    name: "Project",
    pages: [
      { slug: "changelog", file: "changelog.md", title: "Changelog", nav: "Changelog", desc: "Lunarium changelog: Steal An Egg 1.0.0, Knife For Animals 1.0.0, Fisch 1.6.0, 0BSD license, docs & tools." },
      { slug: "contributing", file: "contributing.md", title: "Contributing", nav: "Contributing", desc: "Contribute to Lunarium: pull requests welcome for scripts, docs, tools and skills. 0BSD license." },
      { slug: "disclaimer", file: "disclaimer.md", title: "Disclaimer & License", nav: "Disclaimer & License", desc: "Use at your own risk, not responsible for bans, educational purposes and learning only. Tested on Project Frost and Volt. 0BSD license." },
    ],
  },
];

const PAGES = SECTIONS.flatMap((section) => section.pages.map((page) => ({ ...page, section: section.name })));

// Cache-busting version for CSS/JS so stale browser or Pages caches never break the layout.
const assetFiles = ["style.css", "app.js", "board.js"].map((f) => join(DOCS, "assets", f)).filter((p) => existsSync(p));
const hasher = createHash("sha1");
for (const file of assetFiles) hasher.update(readFileSync(file));
const ASSET_VERSION = hasher.digest("hex").slice(0, 10);

const REPO = "mixutin/lunarium-roblox-luas";
const BOARD_HTML = `
<div id="boardApp" class="board">
  <div class="board-cta">
    <a class="board-btn primary" href="https://github.com/${REPO}/issues/new?template=game-request.yml" target="_blank" rel="noopener">+ Request a game</a>
    <a class="board-btn" href="https://github.com/${REPO}/issues/new?template=feature-suggestion.yml" target="_blank" rel="noopener">+ Suggest a feature</a>
    <a class="board-btn ghost" href="https://github.com/${REPO}/issues" target="_blank" rel="noopener">Open on GitHub ↗</a>
  </div>
  <div class="board-toolbar">
    <div class="board-tabs" role="tablist" aria-label="Filter requests">
      <button class="board-tab active" type="button" data-filter="all" role="tab">All <span class="board-count" data-count="all">0</span></button>
      <button class="board-tab" type="button" data-filter="game" role="tab">Game requests <span class="board-count" data-count="game">0</span></button>
      <button class="board-tab" type="button" data-filter="feature" role="tab">Feature suggestions <span class="board-count" data-count="feature">0</span></button>
    </div>
    <button class="board-refresh" id="boardRefresh" type="button">Refresh</button>
  </div>
  <div class="board-status" id="boardStatus">Loading requests from GitHub…</div>
  <div class="board-list" id="boardList"></div>
  <div class="board-note">Voting happens on GitHub: open any request and add a 👍 reaction. The most upvoted open requests are shown first. Submitted through GitHub issue forms (<code>game-request</code> and <code>feature-suggestion</code> labels).</div>
</div>`;

function esc(s) {
  return String(s).replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;");
}

function slugify(text) {
  return String(text).toLowerCase().replace(/<[^>]+>/g, "").replace(/&[a-z]+;/g, "").replace(/[^a-z0-9\s-]/g, "").trim().replace(/\s+/g, "-");
}

function inline(text, prefix) {
  const codeTokens = [];
  let s = esc(text);
  s = s.replace(/`([^`]+)`/g, (_, code) => {
    const token = `@@CODE${codeTokens.length}@@`;
    codeTokens.push(`<code>${code}</code>`);
    return token;
  });
  s = s.replace(/\[([^\]]+)\]\(([^)]+)\)/g, (_, label, href) => {
    let url = href;
    if (url.startsWith("/") && !url.startsWith("//")) {
      url = prefix + url.slice(1);
    }
    const external = /^https?:\/\//.test(url);
    return `<a href="${url}"${external ? ' target="_blank" rel="noopener"' : ""}>${label}</a>`;
  });
  s = s.replace(/\*\*([^*]+)\*\*/g, "<strong>$1</strong>");
  s = s.replace(/(^|[\s(])\*([^*\n]+)\*(?=[\s).,;:!?]|$)/g, "$1<em>$2</em>");
  s = s.replace(/@@CODE(\d+)@@/g, (_, i) => codeTokens[Number(i)] || "");
  return s;
}

function renderTable(lines, prefix) {
  const parseRow = (line) => line.trim().replace(/^\|/, "").replace(/\|$/, "").split("|").map((c) => c.trim());
  const header = parseRow(lines[0]);
  const rows = lines.slice(2).map(parseRow);
  let html = "<div class=\"table-wrap\"><table><thead><tr>";
  for (const cell of header) html += `<th>${inline(cell, prefix)}</th>`;
  html += "</tr></thead><tbody>";
  for (const row of rows) {
    html += "<tr>";
    for (const cell of row) html += `<td>${inline(cell, prefix)}</td>`;
    html += "</tr>";
  }
  html += "</tbody></table></div>";
  return html;
}

function markdownToHtml(md, prefix) {
  const lines = md.replace(/\r\n/g, "\n").split("\n");
  const out = [];
  const headings = [];
  let i = 0;
  while (i < lines.length) {
    const line = lines[i];
    if (!line.trim()) { i++; continue; }
    if (line.trim() === "[[BOARD]]") {
      out.push("[[BOARD]]");
      i++;
      continue;
    }
    // fenced code
    const fence = line.match(/^```(\w*)\s*$/);
    if (fence) {
      const lang = fence[1] || "";
      const buf = [];
      i++;
      while (i < lines.length && !/^```\s*$/.test(lines[i])) { buf.push(lines[i]); i++; }
      i++;
      out.push(`<pre><code${lang ? ` class="language-${esc(lang)}"` : ""}>${esc(buf.join("\n"))}</code></pre>`);
      continue;
    }
    // headings
    const heading = line.match(/^(#{1,4})\s+(.*)$/);
    if (heading) {
      const level = heading[1].length;
      const text = heading[2].trim();
      const id = slugify(text);
      if (level === 2 || level === 3) headings.push({ level, text: text.replace(/[`*]/g, ""), id });
      out.push(`<h${level} id="${id}">${inline(text, prefix)}<a class="anchor" href="#${id}" aria-hidden="true">#</a></h${level}>`);
      i++;
      continue;
    }
    // hr
    if (/^(-{3,}|\*{3,})\s*$/.test(line)) { out.push("<hr>"); i++; continue; }
    // table
    if (line.trim().startsWith("|") && i + 1 < lines.length && /^\s*\|?\s*:?-{2,}/.test(lines[i + 1])) {
      const tableLines = [line, lines[i + 1]];
      i += 2;
      while (i < lines.length && lines[i].trim().startsWith("|")) { tableLines.push(lines[i]); i++; }
      out.push(renderTable(tableLines, prefix));
      continue;
    }
    // blockquote
    if (line.startsWith(">")) {
      const buf = [];
      while (i < lines.length && lines[i].startsWith(">")) { buf.push(lines[i].replace(/^>\s?/, "")); i++; }
      const html = buf.map((l) => inline(l, prefix)).join("<br>");
      const cls = /^\*\*Note:?\*\*/.test(buf[0] || "") ? ' class="callout note"' : "";
      out.push(`<blockquote${cls}><p>${html}</p></blockquote>`);
      continue;
    }
    // lists
    if (/^\s*[-*]\s+/.test(line)) {
      const items = [];
      while (i < lines.length && /^\s*[-*]\s+/.test(lines[i])) {
        items.push(lines[i].replace(/^\s*[-*]\s+/, ""));
        i++;
      }
      out.push("<ul>" + items.map((it) => `<li>${inline(it, prefix)}</li>`).join("") + "</ul>");
      continue;
    }
    if (/^\s*\d+\.\s+/.test(line)) {
      const items = [];
      while (i < lines.length && /^\s*\d+\.\s+/.test(lines[i])) {
        items.push(lines[i].replace(/^\s*\d+\.\s+/, ""));
        i++;
      }
      out.push("<ol>" + items.map((it) => `<li>${inline(it, prefix)}</li>`).join("") + "</ol>");
      continue;
    }
    // paragraph
    const buf = [line.trim()];
    i++;
    while (i < lines.length && lines[i].trim() && !/^(#{1,4}\s|```|>|\s*[-*]\s+|\s*\d+\.\s+|\|)/.test(lines[i]) && !/^(-{3,}|\*{3,})\s*$/.test(lines[i])) {
      buf.push(lines[i].trim());
      i++;
    }
    out.push(`<p>${inline(buf.join(" "), prefix)}</p>`);
  }
  return { html: out.join("\n"), headings };
}

function layout(page, contentHtml, headings) {
  const depth = page.slug === "" ? 0 : page.slug.split("/").length;
  const prefix = depth === 0 ? "" : "../".repeat(depth);
  const homeHref = prefix || "./";
  const pageHref = (slug) => (slug === "" ? homeHref : prefix + slug + "/");
  const canonical = SITE_URL + (page.slug === "" ? "" : page.slug + "/");

  const sidebar = SECTIONS.map((section) => {
    const links = section.pages.map((p) => {
      const active = p.slug === page.slug;
      return `<a class="nav-link${active ? " active" : ""}" href="${pageHref(p.slug)}" data-nav>${esc(p.nav)}</a>`;
    }).join("\n");
    return `<div class="nav-section"><div class="nav-title">${esc(section.name)}</div>${links}</div>`;
  }).join("\n");

  const idx = PAGES.findIndex((p) => p.slug === page.slug);
  const prev = idx > 0 ? PAGES[idx - 1] : null;
  const next = idx >= 0 && idx < PAGES.length - 1 ? PAGES[idx + 1] : null;
  const pager = `<nav class="pager">
    ${prev ? `<a class="pager-prev" href="${pageHref(prev.slug)}"><span>Previous</span><strong>${esc(prev.title)}</strong></a>` : "<span></span>"}
    ${next ? `<a class="pager-next" href="${pageHref(next.slug)}"><span>Next</span><strong>${esc(next.title)}</strong></a>` : ""}
  </nav>`;

  const toc = headings.length
    ? `<aside class="toc"><div class="toc-title">On this page</div>${headings.filter((h) => h.level === 2).map((h) => `<a href="#${h.id}">${esc(h.text)}</a>`).join("")}</aside>`
    : "";

  let jsonLd;
  if (page.script) {
    jsonLd = {
      "@context": "https://schema.org", "@type": "SoftwareApplication",
      name: `Lunarium ${page.title} Script`, operatingSystem: "Roblox", applicationCategory: "GameApplication",
      url: canonical, downloadUrl: `https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/${page.script}`,
      description: page.desc, isAccessibleForFree: true,
      license: "https://opensource.org/license/0bsd",
      offers: { "@type": "Offer", price: "0", priceCurrency: "USD" },
    };
  } else {
    jsonLd = {
      "@context": "https://schema.org", "@type": "TechArticle",
      headline: page.title, description: page.desc, url: canonical,
      isPartOf: { "@type": "WebSite", name: "Lunarium Docs", url: SITE_URL },
      license: "https://opensource.org/license/0bsd",
    };
  }

  return `<!doctype html>
<html lang="en" data-theme="light">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>${esc(page.title)} | Lunarium Docs</title>
<meta name="description" content="${esc(page.desc)}">
<meta name="robots" content="index, follow">
<meta name="author" content="lunarium">
<link rel="canonical" href="${canonical}">
<meta property="og:type" content="article">
<meta property="og:site_name" content="Lunarium Docs">
<meta property="og:title" content="${esc(page.title)} | Lunarium Docs">
<meta property="og:description" content="${esc(page.desc)}">
<meta property="og:url" content="${canonical}">
<meta property="og:image" content="${SITE_URL}assets/social-preview.png">
<meta property="og:image:width" content="1280">
<meta property="og:image:height" content="640">
<meta property="og:image:alt" content="lunarium.space — Roblox Script Hub banner">
<meta name="twitter:card" content="summary_large_image">
<meta name="twitter:image" content="${SITE_URL}assets/social-preview.png">
<link rel="icon" type="image/png" href="${prefix}assets/logo.png">
<link rel="apple-touch-icon" href="${prefix}assets/logo-512.png">
<link rel="stylesheet" href="${prefix}assets/style.css?v=${ASSET_VERSION}">
<script>(function(){try{var t=localStorage.getItem('lunarium-theme');if(t)document.documentElement.setAttribute('data-theme',t);}catch(e){}})();</script>
<script type="application/ld+json">${JSON.stringify(jsonLd)}</script>
</head>
<body>
<header class="topbar">
  <button class="icon-btn menu-btn" id="menuBtn" aria-label="Open navigation"><span></span><span></span><span></span></button>
  <a class="brand" href="${homeHref}"><img class="brand-logo" src="${prefix}assets/logo.png" alt="lunarium logo" width="30" height="30" style="width:30px;height:30px;object-fit:contain;display:block"><span class="brand-name">lunarium</span><span class="brand-badge">docs</span></a>
  <div class="search-wrap"><input id="navSearch" type="search" placeholder="Search documentation..." autocomplete="off" aria-label="Search documentation"><kbd>/</kbd></div>
  <div class="topbar-actions">
    <a class="top-link" href="https://github.com/mixutin/lunarium-roblox-luas" target="_blank" rel="noopener">GitHub</a>
    <button class="icon-btn" id="themeBtn" aria-label="Toggle dark mode" title="Toggle light / dark">◐</button>
  </div>
</header>
<div class="layout">
  <div class="sidebar-backdrop" id="sidebarBackdrop"></div>
  <aside class="sidebar" id="sidebar">
    <nav class="nav" aria-label="Documentation">
      ${sidebar}
      <div class="no-results" id="noResults" hidden>No matching pages</div>
    </nav>
    <div class="sidebar-foot">Free software under <strong>0BSD</strong> · copy anything</div>
  </aside>
  <main class="main">
    <div class="content-wrap">
      ${page.slug === "" ? `<div class="hero-banner" style="max-width:100%;overflow:hidden"><img src="${prefix}assets/banner.png" alt="lunarium.space — Roblox Script Hub" width="1280" height="512" style="display:block;width:100%;max-width:100%;height:auto"></div>` : ""}
      <article class="markdown">
${contentHtml}
      </article>
      ${pager}
      <footer class="site-footer">
        <span>lunarium · free &amp; open source under 0BSD · tested on <a href="https://projectfrost.live/" target="_blank" rel="noopener">Project Frost</a> (free) and <a href="https://volt.rs/" target="_blank" rel="noopener">Volt</a> (paid)</span>
        <span>Use at your own risk — not responsible for bans. Educational purposes and learning only.</span>
      </footer>
    </div>
    ${toc}
  </main>
</div>
<script src="${prefix}assets/app.js?v=${ASSET_VERSION}"></script>
${page.slug === "board" ? `<script src="${prefix}assets/board.js?v=${ASSET_VERSION}"></script>` : ""}
</body>
</html>
`;
}

// --- build ---
mkdirSync(DOCS, { recursive: true });
for (const page of PAGES) {
  const mdPath = join(CONTENT, page.file);
  const md = readFileSync(mdPath, "utf8");
  const depth = page.slug === "" ? 0 : page.slug.split("/").length;
  const prefix = depth === 0 ? "" : "../".repeat(depth);
  const rendered = markdownToHtml(md, prefix);
  let html = rendered.html;
  if (page.slug === "board") html = html.replace("[[BOARD]]", BOARD_HTML);
  const headings = rendered.headings;
  const outDir = join(DOCS, page.slug);
  mkdirSync(outDir, { recursive: true });
  writeFileSync(join(outDir, "index.html"), layout(page, html, headings), "utf8");
  console.log("wrote", page.slug === "" ? "index.html" : page.slug + "/index.html", html.length, "chars");
}

// 404 page (standalone with absolute project paths so it works at any missing URL)
const BASE = "/lunarium-roblox-luas/";
const notFound = `<!doctype html>
<html lang="en" data-theme="light">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>404 — Page not found | Lunarium Docs</title>
<meta name="robots" content="noindex">
<link rel="icon" type="image/png" href="${BASE}assets/logo.png">
<link rel="stylesheet" href="${BASE}assets/style.css?v=${ASSET_VERSION}">
<script>(function(){try{var t=localStorage.getItem('lunarium-theme');if(t)document.documentElement.setAttribute('data-theme',t);}catch(e){}})();</script>
</head>
<body>
<header class="topbar">
  <a class="brand" href="${BASE}"><img class="brand-logo" src="${BASE}assets/logo.png" alt="lunarium logo" width="30" height="30" style="width:30px;height:30px;object-fit:contain;display:block"><span class="brand-name">lunarium</span><span class="brand-badge">docs</span></a>
  <div class="topbar-actions"><a class="top-link" href="https://github.com/mixutin/lunarium-roblox-luas" target="_blank" rel="noopener">GitHub</a></div>
</header>
<div class="notfound">
  <div class="box">
    <h1>404</h1>
    <p>This page does not exist or has moved.</p>
    <a class="btn-primary" href="${BASE}">Back to the docs</a>
  </div>
</div>
</body>
</html>
`;
writeFileSync(join(DOCS, "404.html"), notFound, "utf8");

// sitemap / robots / nojekyll
const urls = PAGES.map((p) => `  <url><loc>${SITE_URL}${p.slug === "" ? "" : p.slug + "/"}</loc><lastmod>${TODAY}</lastmod><changefreq>weekly</changefreq><priority>${p.slug === "" ? "1.0" : p.script ? "0.9" : "0.7"}</priority></url>`).join("\n");
writeFileSync(join(DOCS, "sitemap.xml"), `<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n${urls}\n</urlset>\n`, "utf8");
writeFileSync(join(DOCS, "robots.txt"), `User-agent: *\nAllow: /\n\nSitemap: ${SITE_URL}sitemap.xml\n`, "utf8");
writeFileSync(join(DOCS, ".nojekyll"), "", "utf8");
console.log("wrote 404.html, sitemap.xml, robots.txt, .nojekyll");
