# How we made the Lunarium scripts (and everything else)

*A behind-the-scenes blog about building a multi-game Roblox script hub, researching games with decompilation and live probes, and open-sourcing every tool we use.*

> **Newest post:** [Testing the Project Frost beta - it's going to be a lot of fun if it keeps adding dev features](/blog/frost-beta/) - trying the Frost beta for Lunarium development and the dev features that would make it a real scripting dev environment.
>
> **More posts:** [Drag a Zombie Home: pretty sure I got manually banned - will test private servers later](/blog/drag-a-zombie-home-ban/) - the testing account got banned while live-testing, it looks like a manual ban, and live testing is paused until I check whether the game supports private servers.
>
> **More posts:** [I switched from Volt to Frost - so the scripts work better on free executors](/blog/switching-to-frost/) - why Counter Duels (and the rest of the hub) is now developed and tested on Project Frost, and what that means for compatibility with free executors.
>
> **More posts:** [Counter Duels with the hub script is honestly really fun](/blog/counter-duels-fun/) - a quick, casual post about why the Counter Duels script is a blast: silent aim, kill effects, night mode, chams, floating particles, ranked bot duels and the presets.
>
> **Build log:** [Counter Duels: building an HvH-style hub script (work in progress)](/blog/counter-duels/) - how the Counter Duels ESP, silent aim, recoil control, spinbot anti-aim, night mode, kill effects and HvH / Semi Legit / Legit presets were built, and why it is still a work in progress.
>
> **Previous post:** [Drag a Zombie Home: building the hub script until a ban interrupted testing](/blog/drag-a-zombie-home/) - how the Drag a Zombie Home script was built and tested live, and why the work stopped when the testing account got banned.

## Where it started

Lunarium began as a small collection of Roblox scripts shared with friends: a Fisch automation hub, a Gakuran combat suite, Rivals and Killstreak aim tools, and a tiny Saber Simulator helper. They all shared the same idea — a clean [WindUI](https://github.com/Footagesus/WindUI) menu with a blue dark theme, instant startup (no loading animation), per-game saved config, and public API functions under `getgenv().LunariumSpace`.

At first the hub and games were served from a Cloudflare worker. Later we moved everything to **GitHub**:

- Scripts and the WindUI mirror load straight from `raw.githubusercontent.com`, so an update is live the moment it is pushed.
- The docs and website are served by **GitHub Pages** from the `docs/` folder.
- Every change is a public commit. The repository is the product.

The loadstring became:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/hub.lua"))()
```

`hub.lua` looks at `game.PlaceId`, picks the matching file under `games/`, downloads it with a cache-busting timestamp and runs it.

## Making the menu feel modern: top scrollable tabs

WindUI puts tabs in a vertical left sidebar (`SideBar` inside `SideBarContainer`), and its `MainBar` shrinks to leave 200 px for that sidebar. As we added more tabs (especially after adding a Rods tab and a Nuke tab to Fisch), the sidebar got crowded and the content area felt narrow.

Instead of forking WindUI, we did layout surgery from the script after `CreateWindow`:

1. Hide `SideBarContainer`, keep it in memory so WindUI's own references never break.
2. Expand `MainBar` to the full window width and subtract only the top bar plus a 42 px tab strip.
3. Reparent the old `SideBar` ScrollingFrame under the top bar, turn it horizontal (`ScrollingDirection = X`, `AutomaticCanvasSize = X`) and rename it `TopTabs`.
4. Flip the inner frame's `UIListLayout` to horizontal and give every tab button a compact fixed width (`58 + title length × 7.8`, clamped 86–196 px) instead of 100% width.
5. Add `<` and `>` arrow buttons that scroll the strip by 190 px, plus a thin scrollbar, mouse drag and touch scrolling.

WindUI's `Window:Tab` still parents new tabs into `SideBar.Frame` and `Window:SelectTab(index)` still works unchanged. We just call `Window:SelectTab(1)` after building the tabs so Overview opens by default. The window was widened from 620×540 to **760×580**.

## Fisch: money, rods and a nuke minigame

### Money Farm

We mapped the fishing flow by probing live:

- Cast with `RF/FishingRod/Cast:InvokeServer(power, true)`.
- The rod tool's `values.state` child tracks the state machine (3 = equipped, 4 = casting, 5 = waiting, 6 = shake, 7 = hooked, 8 = reeling, 9 = landed).
- Reset stuck casts with `RE/FishingRod/Reset:FireServer()`.
- Read coins from `legacyLocalPlayerData.fetch().Stats.coins`.
- Sell with `events.SellAll:InvokeServer()`.

The tricky part was not selling the player's old fish. `InventoryReplicator.Data.Inventory` is a map of unique keys to `{name, sub = {Stack, Weight, Mutation, Favourited, ...}}`. We snapshot the keys when the farm starts and only count new entries that are real fish names from the shared library. Old inventory (over a thousand fish worth millions) stays untouched, while every new catch — even a 75,892 C$ Orchid Anglerfish — is sold. The C$/hour rate uses a rolling 60-second window so the first minute is not misleading.

### The Nuke minigame

Fisch added Nuke items and a "Balance The Nuke!" minigame. The client controller bytecode was 11 KB; we uploaded it to a decompiler and got readable Luau. The core logic is beautifully simple:

- Hidden angle `n2`, clamped to `[-30, 30]`. Pointer rotation is `-90 + 180 * (n2 + 30) / 60`, which simplifies to **`3 × n2`**.
- Q / Left subtracts 5 from the angle, E / Right adds 5.
- A drift tick starts with a 0.2 s interval and speed 0.22, then the interval clamps down to 0.001 s and the speed grows by `0.01 × dt` per tick. Every tick pushes the angle by `sign(angle) × speed` — so it accelerates away from zero.
- If the angle reaches ±30, you fail ("You've triggered the Nuke!" and a remote fires). Survive **10 seconds** and the Nuke is stored in your inventory.

Our auto-balance runs every frame while `PlayerGui.NukeMinigame.Enabled` is true: when `Pointer.Rotation > 12` it presses Left; when `< -12` it presses Right, by calling the button's `Activated` connection with a fake `MouseButton1` input. We tested it live by starting a local minigame: it finished in 10.1 s, 97 presses, maximum pointer angle 12.9°, camera restored. The toggle is **on by default** as requested.

### Rod of the Forgotten Fang

We wanted "auto-get" for a rod that does not exist in a shop. The recipe module gave the answer: **Meg's Fang ×2, Meg's Spine ×2, Lunar Thread ×1, 500,000 C$, level 450, craft once**. The fish library showed both Meg parts are rare Mythical catches in `Ancient Isle Ocean` (and `Livyatan Hunt`).

Next we needed a fishing spot. The zone part `Workspace.zones.fishing["Ancient Isle Ocean"]` sits at `(5927, 98, 311)` with size `(1109, 57, 1509)`. We raycast inside the box, tested several ground points, and found a shore spot at `(5565, 128.5, -195)` facing outward. Fishing there produced Ancient Isle Ocean fish and, in the very first live test of the automation, two Meg's Fangs within three catches.

The crafting UI lives under `PlayerGui.hud.safezone.crafting`: recipe buttons under `items.Rods`, material counts like `0/2` under `preview.list`, and a `Craft` button. The automation opens the anvil prompt, clicks the rod button via `firesignal(target.Activated)`, checks the preview counts, clicks Craft, and confirms ownership with `SharedDataHelper.indexNewFormat(player, {"Rods", "Rod Of The Forgotten Fang"})`. It also waits for the `RodCrafting` model to stream in — our first live test failed because the bench had not loaded yet.

### Moving all rod content together

The UI restructure collected Rod of the Forgotten Fang, Auto-equip rod, Heaven's Rod and Apollo's Song of Light / Sunshot into one **Rods** tab, leaving Auto Fish focused on fishing. Verdant Oath and Ruinous Oath are noted as planned. We documented what we found: Verdant Oath's prompt `"View [12,500,000 C$]"` at `(-2168, -320, -3047)`, Ruinous Oath's Legendary rod entry and Chapel/Passage of Oaths locations.

## Knife For Animals: the biggest research project yet

The newest game is **Knife For Animals** (PlaceId `103535523451445`). Players throw knives from a deck at animals wandering a sea lane, catch them, place them in pens for income per second, train Throw Level on a treadmill for more range, buy better baits/knives and upgrade their base.

The game is large: 216 animals, 19 areas, 50 baits, egg hatching, fusion, quests, playtime gifts, daily rewards, events. We needed to understand it quickly, so we built a repeatable pipeline.

### Step 1: dump all client scripts

Volt exposes `getscriptbytecode(script)` and `writefile`. A probe walked `PlayerScripts.Client.Controllers` and `ReplicatedStorage.Shared.Game`, dumped every controller and shared module as base64 into the Volt workspace, and wrote a catalog of 1,417 script instances. The game's client logic lives in 529 controllers under `PlayerScripts.Client.Controllers` — names like `KnifeController`, `TreadmillTapController`, `ProgressionController`, `BaitShopController`, `ToolbarController`, `SettingsController`, `PlaytimeController`.

### Step 2: batch decompile what we need

A Python script decoded the `.b64` files and sent them to the [lua.expert](https://lua.expert) decompiler API with four parallel workers. About 50 controllers and shared modules came back as readable Luau in under four seconds. We published the pipeline as `dev/tools/volt_dump_scripts.luau` and `dev/tools/batch_decompile.py`.

### Step 3: live probes

Reading code answers "what is possible"; probes answer "what does the server accept". We numbered our probes and ran them with `volt run --client <id>`, filtering tagged output from `volt logs --json`.

Some discoveries from probes:

- **Attributes on the player** pack a ton of state: `ThrowLevel`, `ThrowXp`, `ThrowXpNext`, `ThrowPower`, `TreadmillLevel`, `TreadmillStepReward`, `TreadmillTapOffer`, `TreadmillTapOfferEndsAt`, `PetCapacity`, `EquippedPetCount`, `PetCapacityUpgradeCost`, `EquippedBait`, `BackpackFull`, `OnTreadmill`.
- **Equipped pets** are in `LocalPlayer.EquippedPets` (StringValues with `DisplayName`, `IncomePerSecond`, `Rarity`, `SellValue`, `WeightKg`, `MutationIds`); unplaced pets live in `LocalPlayer.PetInventory`.
- **`require(Shared.Game.Data).client()`** returns the entire save snapshot: `coins`, `foodsOwned`, `equippedFood`, `settings` (including `skipFilms` and `autoSell`), `throwLevel`, `treadmillLevel`, `dailyRewards`, `playtime` and more.

### Step 4: skipping animations & standing still

The official `AutoThrow` gamepass path uses `KnifeStage.enterNow()` — the camera moves to a cinematic aiming stage, the character points the knife, the throw plays, and catches can trigger films. We tried something simpler: send the throw remote directly.

```lua
KnifeThrow:FireServer("throw", {
    id = animal.id,
    from = head.Position + camera.CFrame:VectorToWorldSpace(Vector3.new(0.6, -0.5, -1.5)),
    to = FieldController.aimPoint(animal),
})
```

It worked. The server accepted direct throws while we were standing on the deck, sent back the broadcast echo and `CatchResult {caught=true, speciesId=..., rarity=..., income=..., ...}`, and added the pet to `PetInventory`.

Then the probe showed `{caught=false, reason="TooSoon"}` on every second throw. Testing gaps showed the cooldown after a successful catch is around 3.2 seconds. Our Auto Farm starts at 3.25 s and adds +0.2 s whenever `TooSoon` arrives. No aiming stage, no camera movement, no cutscenes (we also enable the game's own `skipFilms` setting), no Continue prompt — just a character standing on the deck and a stream of notifications.

### Step 5: notifications that tell you what you got

`CatchResult` has everything: species, rarity, `income` (after mutation and size multipliers), `mutationName`, `size`, `isNew`, `autoSold`, `oneIn` and more. Every catch produces a WindUI notification:

- title: `Epic catch` / `Rare NEW catch!`
- body: `[GALAXY] Koala - $2,979/s - BIG`

Plus a native Roblox toast for Epic+ or new species. In our first 16-second live Auto Farm test, the script caught five animals — including a `Shoebill Rare $266K/s Rainbow` and a `BostonTerrier Uncommon $74K/s Rainbow` — while the character stayed at the exact same coordinates (`20.5, 7, -24.5`).

### Step 6: auto train

Probe 11 teleported the character to `(-33, 5.2, -79)` — the training circle in front of the base treadmill — and `OnTreadmill` instantly became true. Throw XP poured in: Throw Level jumped from 6 to 10 in seconds, and a single playtime XP reward later gave 36 million XP. We also saw `TreadmillTapOffer` appear (a numeric token with an expiry timestamp). Firing `TreadmillTap:FireServer(offer)` claimed it, and `ExitTreadmill:FireServer()` hopped back off.

### Step 7: auto upgrades, knives and pets

- **Knives/baits:** `BaitAction:InvokeServer("Buy", id)` and `("Equip", id)` work from anywhere. The shared `Bait` module even exposes `bestToBuy(save)` which picks the highest-priced affordable bait upgrade. Buying a bait unlocks its matching knife. In a live probe we bought `Shrimp` (Camo Knife, ×1.4 multiplier), and our idle progression loop later bought `Cherries` (Flip Knife, ×2) automatically.
- **Treadmill upgrade:** the first attempt from the deck failed silently. Teleporting next to the base `TreadmillSign.UpgradeButton.ButtonTop` and firing `ProgressionAction:FireServer("UpgradeTreadmill")` worked: level 1 → 2 for 45 coins, step reward 12,000 → 28,000. Our script now always visits the sign before upgrading. The same pattern works for the Base sign (`UpgradeBase`, +1 pen slot, costs 36M+).
- **Equip Best:** `PetEquipmentAction:FireServer("EquipBest")` moved all four backpack pets into free pen slots (7/10 → 10/10) and picked the high-income ones. The script triggers it after catches and on a timer.
- **Selling:** `SettingsAction:FireServer("autoSell", "Common", true)` enables the game's own auto-sell for that rarity; we enable Common and Uncommon. For overflow, `SellInventoryItems:InvokeServer({storageIds})` sells chosen backpack pets — our script sorts by income and only sells the worst pets when the backpack is ~65% of the 250 limit.
- **Rewards:** `PlaytimeGifts.state(snapshot, serverTime)` lists ready gifts; `PlaytimeAction:InvokeServer("Claim", seconds)` claims them (we saw cash, an Animal, Lucky Casts and 36M XP). `DailyRewardAction:InvokeServer("Claim")` handles the daily reward.

### Step 8: the Full AFK Loop

With all the pieces working individually, the AFK loop just cycles them:

1. **Progression sweep:** claim rewards, Equip Best, sell worst pets if needed, upgrade pet capacity / treadmill / base when affordable, buy the best affordable bait/knife.
2. **Training phase:** teleport to the treadmill circle, claim tap boosts, train for `afkTrainSeconds` (default 30 s), then exit.
3. **Catch phase:** teleport to the deck, catch the highest base-income reachable animal for `afkCatchSeconds` (default 45 s) with notifications, then loop back.

A live 32-second test with shortened phases showed it cycling cleanly: train 10 s (Throw Level 64 → 70, two tap boosts), catch 12 s (three catches), train again to level 75, then stop and exit the treadmill. Meanwhile the idle progression loop had already upgraded the treadmill to level 7, claimed playtime rewards up to millions of coins, and bought the Cherries knife — all while we were writing the docs for it.

## Open sourcing everything

We think the tooling and knowledge are as valuable as the scripts, so we published all of it under the **0BSD license**:

- **Scripts** (`games/*.lua`, `hub.lua`) and the WindUI mirror
- **Development tools** (`dev/tools/`): publish pipeline, dumper, Volt script dumper, batch decompiler
- **Probes** (`dev/probes/`): every research script we wrote for Fisch and Knife For Animals
- **OpenCode skills** (`dev/skills/`): the Volt CLI and Roblox script dev skills our AI agent uses
- **Documentation**: this site, the decompiled game notes for Knife For Animals, Fisch and Gakuran, and the full development workflow

**0BSD means you can copy our scripts and features into your own work, with or without attribution.** We switched from MIT to 0BSD because we want people to be able to take any feature — the top-tab WindUI layout, the Nuke auto-balance, the direct throw loop, the AFK cycle, our AI skills — and build their own scripts or AI tooling without worrying about notices.

## What we learned

- **Research before code.** Reading the game's own config modules and controllers turned guesses into exact numbers (values, cooldowns, payload formats).
- **Probes catch what code doesn't tell you.** The decompiled code showed the aiming stage; probing showed the server happily accepts direct throws. The code showed the upgrade remote; probing showed it needs proximity to the sign.
- **Decompile for docs, verify live.** Decompiled output is best treated as documentation. Always confirm with a controlled live test before building automation.
- **Keep automation honest and safe.** Active toggles never auto-start from config; risky presets are labelled; everything performs normal game actions with delays. And still: use at your own risk, not responsible for bans, educational purposes only.
- **Document everything.** The screenshots we can't show are replaced by reproducible steps, payloads and numbers in the docs.

## Links

- Repository: https://github.com/mixutin/lunarium-roblox-luas
- Docs site: https://mixutin.github.io/lunarium-roblox-luas/
- Tested on: [Project Frost](https://projectfrost.live/) (free) and [Volt](https://volt.rs/) (paid)

*Thanks for reading — now go copy something and make it yours (0BSD).*
