# Publish pipeline, caching, and live reload

## Comment stripping & file mappings

`scripts/publish_github.mjs` reads source `.luau` files from the dev workspace and writes comment-free `.lua` files into the repo:

| Output | Source |
| --- | --- |
| `hub.lua` | `lunarium.hub.luau` |
| `games/knifeforanimals.lua` | `lunarium.knifeanimals.luau` |
| `games/fisch.lua` | `lunarium.space.luau` |
| `games/gakuran.lua` | `lunarium.gakuran.luau` |
| `games/rivals.lua` | `lunarium.rivals.luau` |
| `games/killstreak.lua` | `lunarium.killstreak.luau` |
| `games/sabersim.lua` | `lunarium.sabersim.luau` |
| `games/grandpa_horseshoe_esp.lua` | `fisch-grandpa-crab-esp/grandpa_horseshoe_esp.lua` |

- Source of truth lives outside the public repo (private dev workspace). Only comment-stripped published files go to `games/`.
- The stripper preserves strings, long-bracket strings, short comments (`--`), long comments (`--[[ ]]`, `--[=[ ]=]`), and replaces removed comments with matching newlines.
- `LUNARIUM_SRC` / `LUNARIUM_REPO` env vars override the default local paths.
- Always compile-check BOTH the source and the stripped output with `luau-compile` before committing.
- Check published scripts for forbidden terms (case-sensitive `\bAI\b`) and leading `--` comments.

## Raw GitHub caching (important while testing)

- Scripts load from `https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/...` with a cache-busting `?v=os.time()` query from `hub.lua`.
- In practice, `game:HttpGet` (and sometimes the raw CDN edge) may still return the previous content for several minutes after a push, even with a query string. For **iterative live tests**, load from a commit-SHA URL instead:

```lua
local sha = "<full 40-char commit sha>"
local url = "https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/" .. sha .. "/games/knifeforanimals.lua?x=" .. tostring(os.time())
local src = game:HttpGet(url)
local fn, err = loadstring(src)
if not fn then print("[ld] compile err", err) return end
print("[ld] run ok=", pcall(fn), "version=", getgenv().LunariumSpace and getgenv().LunariumSpace.Version)
```

- Use `git rev-parse HEAD` after pushing to get the SHA.
- Before testing a new version, unload the previous hub instance to avoid duplicate UI/loops (the script itself also cleans `genv[SCRIPT_KEY]`):

```lua
local api = getgenv().LunariumSpace
if api and api.Unload then pcall(api.Unload) end
```

- Then test the real user flow at least once:
```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/hub.lua"))()
```

## Standard verification sequence

1. `$env:TEMP\opencode\luau\luau-compile.exe source.luau` → exit 0
2. `node publish_github.mjs`
3. `$env:TEMP\opencode\luau\luau-compile.exe repo\games\<file>.lua` → exit 0
4. `git add -A; git commit -m "..."; git push origin main`
5. `git rev-parse HEAD` → load SHA URL in live client via `volt run --client <id> loader.luau`
6. `volt run --client <id> probe.luau` to call API / start automation; `volt logs --client <id> --tail N --json` and filter by tags
7. Verify no errors (`loop error`, `Stack Begin`) and that state/toggles/progress match expectations
8. Docs: `node dev/site/build_docs.mjs`; commit + push; wait for Pages build:
   `gh api repos/mixutin/lunarium-roblox-luas/pages/builds/latest --jq '{status,commit}'`
9. Fetch live site page + assets to confirm new markers (and optionally take a headless Edge screenshot: `msedge.exe --headless=new --disable-gpu --window-size=1600,1100 --screenshot=out.png URL`).

## Hub loader (`lunarium.hub.luau`)

```lua
local HUB_VERSION = "1.6.0"
local BASE_URL = "https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main"
local GAMES = {
	[3823781113] = { Name = "Saber Simulator", Path = "/games/sabersim.lua" },
	[138485390344924] = { Name = "Killstreak", Path = "/games/killstreak.lua" },
	[17625359962] = { Name = "Rivals", Path = "/games/rivals.lua" },
	[117398147513099] = { Name = "Rivals", Path = "/games/rivals.lua" },
	[128736949265057] = { Name = "Gakuran", Path = "/games/gakuran.lua" },
	[16732694052] = { Name = "Fisch", Path = "/games/fisch.lua" },
	[103535523451445] = { Name = "Knife For Animals", Path = "/games/knifeforanimals.lua" },
}
```

- The loader sets `getgenv().LunariumHub = { Version, PlaceId, Game, Supported, NoLoader = true, Destroy = function() end }`, cleans up an older hub, downloads `BASE_URL .. Path .. "?v=" .. os.time()`, compiles with `loadstring`, and runs in `pcall`.
- Add one entry per new game (and one docs page + home table row + README table row).

## Docs site publishing

- Source markdown: `dev/site/content/*.md`; generator: `node dev/site/build_docs.mjs`; output `docs/`.
- Generator registers pages in `SECTIONS` (drives nav, prev/next, sitemap). Slugs map to directories: `dev` → `docs/dev/index.html`, `dev/decompiled/knifeforanimals` → nested.
- Static assets live in `docs/assets/`; CSS/JS links carry `?v=<content hash>` (computed from `style.css`, `app.js`, `board.js`) — never remove this or browsers may mix cached old CSS with new HTML (which breaks image sizes/layout).
- The generator converts internal `/...` links to relative paths; custom page UI (the requests board) is injected at `[[BOARD]]` in `board.md`.
- Keep markdown copies in `dev/docs/` in sync for GitHub browsing (`board.md`, `development.md`, `decompiling.md`, `tools.md`, `skills.md`, `contributing.md`, `decompiled/*`).
- GitHub Pages serves only `docs/` from `main`; builds take about 30–90 seconds.
