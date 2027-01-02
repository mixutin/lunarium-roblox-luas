# Ascendia Online - technical notes

Technical notes from decompiling and live-probing **Ascendia Online** (PlaceId `99739404483021`, game name "[XMAS] Ascendia Online" by Joycade Studios, GameId `10766075166`) for the Lunarium hub script, published for **educational purposes and learning only**.

> Only client-visible code and replicated data are documented. This page describes mechanics, remote names, payload shapes and data structures - it does not redistribute game source code.

## How it was dumped

- Every Lua source container reachable on the client was catalogued with `#getscriptbytecode(script)`: **1,880 scripts** in total.
- A selected set of controllers and data modules (Quests, Menu.Tabs.Quests, QuestTracker, QuestGuide, QuestBoardNotices, QuestChests, AutoFarm, WeaponController, Skills, HitboxController, Projectile, InputPulse, Settings, Settings data, Quests data, Skills data, Mobs data, Weapons, Progression, SpawnService, Hurtbox, RequestClient, the main `Client` LocalScript, `QuestMarkers`, `OasisQuests`, `TuskHunter` + the live `Settings` controller) was exported as base64 bytecode and batch-decompiled through the lua.expert API.
- Every payload below was verified live on the running client (Project Frost) with read-only probes first and single reversible requests after.

## Script map (what is actually on the client)

| Area | Scripts | Bytecode | What is inside |
| --- | --- | --- | --- |
| `Players.<LocalPlayer>.PlayerScripts` | 555 | ~4.35 MB | `Client` (main LocalScript, 26 KB), `Client.FX.*` (498 VFX modules for weapons, skills, mobs, cutscenes) and `Shared.*` (57 non-FX modules: `QuestMarkers`, `OasisQuests`, `TuskHunter`, `SaveSlots`, `Creator`, `SlotMenu`, `WeaponSync`, `AuraWeapons`, `DuneMobs`, ...) |
| `ReplicatedStorage` | 670 | ~10.04 MB | `Modules.*` (569 scripts) + assets/VFX/analytics (101 scripts, e.g. `TopbarPlus`, `MegaCelebrationPack`, `GoatAnalytics`) |
| `StarterPlayer` | 616 | ~4.70 MB | template copies of the `PlayerScripts` tree (`StarterPlayerScripts` mirrors `Client` + `Client.FX` + `Shared`) |
| `StarterGui` | 3 | ~55 KB | default GUI templates |
| `Workspace` | 36 | ~280 KB | `TestPlace.MobLab` showcase scripts (dev place leftovers) |

`ReplicatedStorage.Modules` breakdown: **Controllers 278 scripts (146 top-level controllers)**, **Data 191 scripts (77 top-level data modules)**, **Packages 72**, **Services 9**, DuneLab 14, TimeStopV3 4, MuteDuration 1.

Largest scripts on the client: `Menu.Tabs.Store` 423 KB, `Menu.Tabs.Inventory` 296 KB, `Controllers.AdminPanel` 264 KB, `Shared.Creator` 240 KB, `DuneLab.Rigs.Viper` 181 KB, `Client.FX.Skills.SwordArt` 157 KB, `DuneLab.Rigs.Sphinx` 155 KB, `Controllers.Guild` 145 KB, `Controllers.Market` 145 KB, `Menu.Tabs.Mastery` 119 KB, `Market.V3` 117 KB, `Controllers.BossTimers` 115 KB, `Controllers.WingAnimator` 115 KB, `ChatController` 106 KB, `Controllers.QuestChests` 103 KB, `Shared.SaveSlots` 102 KB.

### ReplicatedStorage.Modules.Data (77 modules)

`Weapons`, `Armors`, `Accessories`, `Consumables`, `Materials`, `Mobs`, `Progression`, `Rarities`, `Quality`, `WeaponClasses`, `Builds`, `Settings`, `ExperimentalWeapons`, `WeaponEffects`, `SkillTrees`, `Balance`, `Skills`, `Races`, `Lineages`, `Appearance`, `WeaponAnimations`, `SwordArts`, `SwordArtIcons`, `Mounts`, `UpdateLog`, `Quests`, `Beacons`, `Regions`, `Recipes`, `Upgrades`, `Merchant`, `Shrine`, `Social`, `Blessings`, `Titles`, `Auction`, `Guilds`, `Starters`, `Onboarding`, `StaffThemes`, `WingClips`, `Wings`, `GameVersion`, `RootHallsPreload`, `LoadingTips`, `LoadingScenes`, `OrvynPoses`, `SpinPacks`, `Market`, `StorePacks`, `Auras`, `GiftProducts`, `GamePasses`, `Events`, `MarksCap`, `GojoBundle`, `Ferry`, `ZoneGates`, `Floor2ArmorPending`, `RaceShop`, `SlotProduct`, `Drops`, `NumberedBundles`, `BagProduct`, `RaceAccessories`, `AuraIconArt`, `CallCategories`, `Floors`, `ShadowLordBundle`, `OverHeavenBundle`, `MonarchRules`, `MonarchIcons`, `UnderworldPending`, `PassTierProducts`, `XmasItems`, `WinterSchedule`, `ChristmasBundles`.

`Data.Weapons` groups weapons by rarity (`Common`, `Uncommon`, `Rare`, `Epic`, `Legendary`, `Divine`, `Stands`, `Sacred Treasure`) with helpers such as `GetByName`. `Data.Mobs` is a lookup (`GetByName`) that resolves mob config modules under `Data.Mobs.*` (78 mob definitions: `Boar`, `Direwolf`, `Wolf`, `Moonfang`, `Slime`, `Crab`, `Treant`, `Ghost`, `Zombie`, `Butcher`, `Tyrant`, `Bramwell`, `Vorgath`, `Mushroom`, `Lazy`, `Orc`, `Kodo`, `SeaMonster`, `Leviathankin`, `FireKing`, `Beholder`, `ArcaneGuardian`, `ElderBeholder`, `Thornling`, `KingCrab`, `MossShaman`, `Vespera`, `StarfrostStag`, `Rimehulk`, `Shardwraith`, `Vaelrime`, `Skaldris`, `IceSlime`, `CairnWarden`, `RaiderCaptain`, `Shardcrawler`, `FrostcrowRaider`, `FrostboneWarrior`, `Snowbrute`, `RimefangAlpha`, `GlacialShardcrawler`, `RimewingBat`, `Glacius`, `Frostshade`, `RimeblightWeaver`, `Igris`, `Escanor`, `Yeti`, `Tusk`, `Centaur`, `Dunelance`, `Duneworm`, `GoldenBeetle`, `Rocknose`, `SandGolem`, `SandViper`, `Sandworm`, `Scorpion`, `SunSphinx`, `Varkesh`, `Wasp`, `FireGolem`, `CinderTyrant`, `ArmoredArmadillo`, `MinotaurHammer`, `Anubis`, `MinotaurAxe`, `GildedSandworm`, `TripleT`, `MinotaurWarlord`, `Cerberus`, `UnderworldTree`, `Pallbearer`, `Overlord`, `AshenPatriarch`, `Gargoyle`, `InfernalJailer`, `CellJailer`, `WinterKing`). `GetByName("Slime").displayName` gives the display name used in quest text ("Slime", "Wolf", ...).

### ReplicatedStorage.Modules.Controllers (146 top-level controllers)

Notable controllers (size, purpose):

| Controller | Purpose |
| --- | --- |
| `WeaponController` (56 KB) | Local weapon handling: equip, M1 swings (`Use`), hit confirmation, projectile fire, animation tracks, bow draw, auto-aim cone |
| `Skills` (61 KB) | Skill bar state, cooldowns, casting (`Cast`), binds/pads, arrows, resource checks |
| `AutoFarm` (12 KB) | The game's official auto-combat: `AutoM1`, `AutoSkills`, `AutoRejoin` (see below) |
| `Settings` (10 KB) | Reads/writes `Data.Settings`, mirrors to `LocalPlayer` attributes, sends `Settings` requests |
| `Menu` (36 KB) + `Menu.Tabs.*` | Game menu (top tabs Inventory, Skills, Mastery, Travel, Players, Store, Quests, Settings); `Menu.Tabs.Quests` is the quest board UI |
| `QuestChests` (103 KB) | Reward chest visuals, prompts, reveal/open logic and `QuestChest` request |
| `QuestTracker` (8 KB), `QuestGuide` (13 KB), `QuestBoardNotices` (6 KB) | HUD quest tracker, guide markers, board notices |
| `Projectiles` (28 KB), `HitboxController` (7 KB), `HitFeedback` (10 KB), `HealthBars` (5 KB) | Projectiles, hitboxes, damage numbers, overhead health bars |
| `CombatController` (233 B) | Tiny stub |
| `MovementController` (50 KB), `TouchControls` (37 KB), `InputPulse` (7 KB), `SkillBar` (43 KB), `KeyBinds` (1.6 KB) | Movement/input/skill bar |
| `GamepadNav`, `ShiftLock`, `CameraMode`, `CameraShake`, `CameraTrace`, `FirstPersonHands` | Camera, lock, input modes |
| `Beacons` (33 KB), `Ferry` (37 KB), `TravelLoading` (12 KB), `ZoneGates` (9 KB), `Regions` (15 KB) | Fast travel beacons, ferries, region checks |
| `Guild` (145 KB), `Market` (145 KB), `Market.V3` (117 KB), `Auction` (43 KB), `Social` (21 KB), `Trade`? (remotes `Trade_RF`, `Party_RF`, `Mail_RF`) | Social/economy systems |
| `BossTimers` (115 KB), `WingAnimator` (115 KB), `WingFlight` (38 KB), `MountController` (71 KB), `MountAnimator` (48 KB) | World bosses, wings, mounts |
| `Pet/Companion`: `Companions`, `ShoulderPets`, `OrbitVanity`, `AuraMotion`, `AuraFit`, `CapeCloth` | Cosmetics and companions |
| `AdminPanel` (264 KB), `AdminPages`, `AdminV2`, `AdminLedgerPage`, `AdminGrantsPage`, `TesterPanel`, `TestPanel`, `TesterWeapons`, `TesterBalance`, `QuickBan`, `ServerBrowser` | Admin/tester tools shipped to the client (mostly gated by access checks) |
| `Onboarding` (64 KB), `Guide` (38 KB), `GuideScenes` (71 KB), `StarterChoice` (60 KB), `DaveTalk` (61 KB), `WitchTalk`, `Merchant`, `Forge`, `Shrine` | NPC dialogue and onboarding |

Other controllers (all present as direct children of `Controllers`): `FrostLynx`, `Observe`, `LoadingScreen`, `IgrisHall`, `MegaCelebrationCard`, `DemonClaws`, `Cinematic`, `DunewormBodies`, `WeaponFX`, `SanctuaryEntry`, `TripleTBodies`, `TripleTSounds`, `Stand`, `Compass`, `SwordArts`, `SlimeBodies`, `Ragdoll`, `EffectsFilter`, `FireSounds`, `KiLock`, `UILayout`, `UILayoutEditor`, `GuideMarkers`, `PartyMarkers`, `LineageStyle`, `BodyRestore`, `NecklaceSway`, `JoinFallback`, `CrabBodies`, `HanmaFX`, `SecretGleam`, `MountWings`, `GiftCard`, `AmmoCounter`, `Music`, `Ambience`, `HeldPrompts`, `KitsuneTails`, `JumpLock`, `BodyScale`, `Afterimage`, `GunStance`, `ChatTails`, `ChatController`, `PurchaseCelebration`, `Atmosphere`, `Titles`, `ContentWarm`, `FloorTravelScreen`, `BorderDrag`, `WindLines`, `WorldReady`, `SacredSweep`, `SpeedLines`, `Recolor`, `MerchantBreath`, `ScreenScale`, `Snowfall`, `Sfx`, `GunSpin`, `MobIdleHold`, `ArmorWarm`, `FlightGuard`, `TelegraphDeath`, `EtherealFx`, `VFX`, `MobGlide`, `JoinLayout`, `PlayerBump`, `Landing`, `SkyLimit`, `FlowEffects`, `HeldByBone`, `ThrustAim`, `MenuQuiet`, `SlotUIState`, `WeaponPreload`, `PreloadPace`, `Underwater`, `Observe`.

### ReplicatedStorage.Modules.Services (9)

`SpawnService`, `MapGround`, `PlaneMover`, `WaterLevel`, `Hurtbox`, `TsunamiWave`, `SkillAirborne`, `CruelSunAim`, `DunewormMotion`.

- **SpawnService** (server only): `CharacterAutoLoads = false`; `Spawn(player, cframe)` calls `LoadCharacterAsync` / `LoadCharacterWithHumanoidDescriptionAsync` with retries after 1 / 2 / 4 s, `RequestStreamAroundAsync(position, 6)` and parents the new character to **`Workspace.Alive.Players`** (not `Workspace`).
- **Hurtbox** / **MapGround**: hitbox helpers and raycast params for ground checks.

### Packages

`Modules.Packages.NetRay` - the networking framework (Client `RequestClient`/`ClientEvent`/`ClientManager`, Server `RequestServer`/`ServerEvent`/`ServerManager`, Shared `Serializer`, `Compressor`, `TypeChecker`, `CircuitBreaker`, `Middleware`, `Queue`, `Errors`, `Constants`, `DynamicSender`, `Utilities` + `ThirdParty` Promise/SignalPlus/BinaryEncoder + 40 binary `Types`). Also `StateService` (flags like `WeaponEquipped`, `Unable`), `Promise`.

## Networking

### NetRay request protocol

Every feature remote is a NetRay **request event** registered on the client with `NetRay:RegisterRequestEvent(name, { timeout = 10 })`. It maps to a `ReplicatedStorage.NetRayRemotes.<Name>_RF` RemoteFunction.

- Client call: `request:Request(payload)` returns a Promise; `:andThen(function(response) ... end):catch(function(err) ... end)`.
- The server answers with a table: `{ ok = true }` on success, or `{ ok = false, message = "..." }` / `{ ok = false, reason = "NoAmmo", cooldown = n }` on failure. Some requests also return data fields (e.g. skill cooldowns).
- Client-side throttling exists in `ClientManager:CheckOutgoingThrottle()` ("Request throttled: too many outgoing requests") and optional circuit breakers per event.
- Registering the same event name again from another script returns a working request object (verified live), so external scripts can piggyback on the same `_RF` remotes.

### NetRayRemotes (47 remotes)

RemoteFunctions (43): `WeaponRequest_RF`, `Arrows_RF`, `Auction_RF`, `Merchant_RF`, `Bank_RF`, `Sell_RF`, `Dave_RF`, `Skills_RF`, `SpinPacks_RF`, `Guide_RF`, `CastSkill_RF`, `WeaponSkill_RF`, `Servers_RF`, `Rejoin_RF`, `Gift_RF`, `WorldBossReady_RF`, `Guild_RF`, `Market_RF`, `Titles_RF`, `Stand_RF`, `Revive_RF`, `Settings_RF`, `Inventory_RF`, `CallAdmin_RF`, `Tester_RF`, `OwnerItems_RF`, `Admin_RF`, `Quests_RF`, `QuestChest_RF`, `Orvyn_RF`, `Landing_RF`, `Beacons_RF`, `Witch_RF`, `Forge_RF`, `Party_RF`, `Trade_RF`, `Mail_RF`, `Shrine_RF`, `Sprint_RF`, `Dodge_RF`, `Creator_RF`, `OverHeavenFirstView_RF`, `Slots_RF`.

RemoteEvents (4 inside NetRayRemotes): `AdminNote`, `AdminAccess`, `FerryNotice`, `VFX`.

### Other remotes in ReplicatedStorage

RemoteEvents: `MountEvent`, `WingEvent`, `VesperaEntry`, `SessionAuditReport`, `MonarchFX`, `DungeonNotice`, `GroupXPReward`, `MarketNote`, `WatchPulse`, `AddMarks`, `UnlockAllSkills`, `AdminSpawnItem` (RF), `DupeItem`, `GiveCrowns`, `GAEvent`, plus `BossSpawns` folder and RemoteFunctions `MonarchAction`, `SetLevel`. (Older/admin/debug-style remotes stay replicated; the Lunarium script does not touch them.)

### Payloads verified or read from the client code

| Request event | Payload | Notes |
| --- | --- | --- |
| `Quests` | `{ Action = "Take", Id = questId }` | Take an offered quest. Requires being near a board that offers it for the current window and a free slot (max 3). Server reply `{ ok = true }` / `{ ok = false, message = "..." }` |
| `Quests` | `{ Action = "Abandon", Id = questId }` | Drop an active quest |
| `Quests` | `{ Action = "Pin", Id = questId, Pinned = bool }` | Pin/unpin in the tracker. For an inactive quest it replies `{ ok = false, message = "You don't have that quest" }` |
| `QuestChest` | `{ Id = chestId }` | Open your chest (must be near it: `ChestReach = 12`). Success sets the chest's `OpenedAt` attribute |
| `QuestChest` | `{ Id = chestId, Reveal = true }` | Reveal chests with `RevealOnLook` before opening |
| `Settings` | `{ Action = "Set", Key = key, Value = value }` | Persist a setting (client waits 0.4 s, then sends; reverts locally if the server rejects) |
| `Settings` | `{ Action = "SetMany", Values = { {key, value}, ... } }` | Bulk settings |
| `Settings` | `{ Action = "Redeem", ... }` | Code redemption |
| `WeaponRequest` | `{ Request = "EquipLogic", Equip = ..., Force = bool }` | Equip/unequip weapon logic |
| `WeaponRequest` | `{ Request = "Use", Swing = ..., ... }` | Start an M1 swing (melee) |
| `WeaponRequest` | `{ Request = "HitConfirm", Token = attackToken, Swing = ..., Targets = { ... } }` | Confirm melee hit targets |
| `WeaponRequest` | `{ Request = "HitMiss", Token = attackToken }` | Melee swing missed |
| `WeaponRequest` | `{ Request = "Fire", Token = ..., Origin = Vector3, Direction = Vector3 }` | Ranged shot (projectile weapon) |
| `WeaponRequest` | `{ Request = "Burst", Token = ..., Position = Vector3 }` | Magic projectile burst on impact |
| `Arrows` | `{ Action = "Landed", ... }` | Arrow landing |
| `CastSkill` | skill payload from `Skills.Cast(skillId)` | Reply includes `ok`, `cooldown`, `reason` (e.g. `"NoAmmo"`), `message` |
| `Skills` / `WeaponSkill` | bind/move/use requests from `Modules.Controllers.Skills` | Skill bar management |

## Player data model (`LocalPlayer.Data`)

The client reads almost everything from a `Data` folder on the Player (replicated/kept in sync by the server):

- `Progression` -> `Level` (NumberValue), `Xp`, ...
- `Quests` -> `Active` (NumberValue per quest id = progress count), `Taken` (NumberValue per quest id = window index it was taken in), `Completed` (NumberValue per quest id = total completions), `Pinned` (BoolValue per quest id)
- `Settings` -> one ValueBase per setting key (66 keys, e.g. `AutoM1` = BoolValue false)
- `Equipment` (`Weapon`, ...), `Inventory`, `Currencies`, `Weekly`, `Travel`, `Appearance`, `Titles`, `Mounts`, `Onboarding`, `SkillBinds`, `SkillPads`, `DisabledSkills`, `HiddenSkills`, `FoundSkills`, `Defeated`, `BossRewards`, `Seen`, `Guide`, `GuideHints`, `RedeemedCodes`, `PlayTime`, `Index`, `Dave`, `Ferry`, `Race`, `Lineage`, `Blessing`, ... plus flat values like `FirstCharacter`, `Created`, `Height`, `RaceRolls`, `LineageRolls`, `SprintToggleMigrated`.

Attributes on LocalPlayer mirror key state, e.g. `AutoM1`, `AutoSkills`, `AutoOpenChests`, `AutoRejoin`, `AutoAimMode`, `MenuOpen`, `InMatch`-style flags, `QuestBoardInReach`, `TradeRequests`, `Frozen`, `InCreator`, `InSlotMenu`, `ChoosingSlot`, `Mounted`, `MountBusy`, `ShiftLocked`, `FieldOfView`.

## Quest system

Everything lives in `ReplicatedStorage.Modules.Data.Quests` (data + pure functions) and `Controllers.Menu.Tabs.Quests` (board UI) / `Controllers.QuestChests` (chests).

### Constants (exported by the module)

| Constant | Value | Meaning |
| --- | --- | --- |
| `MaxActive` | 3 | Max active quests at once |
| `RefreshSeconds` | 900 | Board offers rotate every 15 minutes |
| `BoardSlots` | 9 | Offers per board per window |
| `StarterSlots` | 3 | First 3 slots are forced tier F (fall back upward if a tier pool is empty) |
| `SChance` | 0.2 | Chance per S-tier quest to roll into a board (boards without `NoS`) |
| `BoardReach` | 30 | Max distance from a board's bounding box centre to take quests |
| `BoardPromptReach` | 28, `BoardKey` = "E" | Interaction prompt |
| `ChestSeconds` | 60, `ChestReach` = 12, `ChestDistance` = 7 | Reward chest lifetime and interaction range |
| `MinibossRefreshSeconds` | 3600, `MinibossSlots` = 3 | Hourly miniboss board |
| `EarlyLevel` | 11, `MaterialShare` = 0.4 | Reward tuning |
| `HomeBoard` | `"Town"` on floor 1, `"Emberhold"` on floor 2 | Default board |
| `BoardTag` | `"QuestBoard"` | CollectionService tag on board models |

### Tiers and rewards

`Quests.Tiers` defines rarity/weight per tier; `TierRewards[tier]` gives `Experience`, `EarlyExperience`, `Marks`, `MinExperience`, `MinMarks`, `Crowns = { min, ... }`, `Moonstone` (A/S only). Tier orders `Quests.TierOrder = { "F", "C", "B", "A", "S" }` (F lowest). Cheat sheet: F (1.5x exp, min 150 exp / 25 marks), C (1.5x, 400 / 80), B (1.5x, 900 / 150), A (2x, 2000 / 400, moonstone 0.0175), S (2x, 7500 / 1400, moonstone 0.07). Chest loot tables: `ChestMaterials`, `ChestCrystals`, `ChestArmor` (`DapperBruiser`), `ChestWeapons` (`ZombieSword`, `SunRapier`, `StoneheartBlade`), `ChestSkills`.

### Quest definitions

`Quests.Definitions` holds **180 quests**: 173 `Defeat` (154 repeatable board quests after excluding 19 minibosses and disabled ones), 5 `Visit` (all `Enabled = false` / `Outside = true`, e.g. `ReturnToGate`, `WardenAttune`, `FindLazyDave`, `LetterForRestelia`, `FindDaveSpot`), 2 `Guide` (`LearningMechanics`, `CraftLeather`). By floor: 51 (floor 1), 50 (floor 2), 79 (floor 3). By tier: A 61, B 43, C 22, F 20, S 34.

Every entry looks like:

```lua
SlimeSweep = {
    Tier = "F",
    Order = 1,
    Name = "Slime Sweep",
    Objective = { Kind = "Defeat", Mob = "Slime", Count = 6 },
    LevelRequirement = 1,
}
```

Fields seen across definitions: `Tier`, `Order`, `Name`, `Objective` (`Kind`, `Mob`, `Count`, or `Text`/`Spot`/`Radius`/`Label`/`Area` for Visit), `LevelRequirement`, `Miniboss`, `Floor` (default 1), `Enabled = false`, `BonusLoot`, `Reward`, `Giver`, `Outside`, `Oasis`, `Yields`, `ChestAt`, `ChestPool`, `FixedLoot`. Helpers: `Quests.ObjectiveText(def)` ("Defeat 6 Slimes"), `Quests.FloorOf(id)`, `Quests.OnThisFloor(id)`, `Quests.Rank(id)` (tier * 100 + order).

Example floor-1 Town offers (window 1998773): `SlimeSweep` (F, 6 Slime), `SlimeSplatter` (F, 12 Slime), `BoarTrouble` (F, 4 Boar), `BoarPatrol` (F, 8 Boar), `TusksAndHide` (C, 12 Boar), `ThinThePack` (C, 5 Wolf), `WolfTracks` (C, 8 Wolf), `WolfWinter` (B, 15 Wolf, offered at Plateau), `Deadwood` (B, 5 Treant).

### Boards

`Quests.Boards` lists 10 boards: `Town` (Town Square: Slime, Boar, Wolf, Treant, Direwolf; minibosses Kodo, Lazy; `NoS = true`), `Beach` (The Beach: Crab, Tyrant, SeaMonster, Leviathankin; miniboss Tyrant), `Plateau` (The High Plateau: Butcher, Moonfang, Zombie, Ghost, Wolf, Direwolf, Leviathankin; minibosses Butcher, Moonfang), `RootHalls` (The Root Halls: Beholder; miniboss Vorgath), `Emberhold` (floor 2), `F2_B1_Board` (The Old Refuge), `F2_B2_Board` (The Frozen Sanctuary), `F2_IceOcean_Board` (The Ice Ocean), `F3_LastSun_Board` (The Last Sun Dungeon), `F3_Hades_Board` (Hades). `Quests.BoardOrder` fixes their order (used as the RNG salt).

`Quests.BoardModels()` resolves board models to instances: `Workspace.TownSquare.QuestBoard`, children of `Workspace.QuestBoards.<BoardId>`, CollectionService-tagged `QuestBoard` models, and `QuestBoard` models inside `Workspace.Dungeons` / `Workspace.Sanctuaries` (resolved via the `BoardId` attribute). `Quests.NearestBoard(position)` returns `(boardId, distance)` using `Model:GetBoundingBox().Position`. `Quests.ResolveBoardId(id, floor)` and `Quests.MinibossBoard(id)` help map ids.

Board world positions observed on floor 1: Town (`Workspace.TownSquare.QuestBoard`) around `(1602.4, 8.8, -728.7)`, Beach (`Workspace.QuestBoards.Beach`) `(804.5, 7.4, 62.7)`, Plateau (`Workspace.QuestBoards.Plateau`) `(2409.3, 63.2, -75.8)`. `RootHalls` has offers but no physical board model on the client.

### Offers: how the 9 quests per board are chosen

`Quests.Offers(window, boardId)` is deterministic and cached per `boardId .. ":" .. window`:

1. `random = Random.new(window * 7919 + 1013 + boardIndex * 104729)` where `boardIndex = table.find(BoardOrder, boardId)`.
2. Pool per tier = definitions that are `Enabled ~= false`, not `Miniboss`, `Floor == board.Floor`, and `Objective.Mob` inside `Boards[boardId].Mobs`, sorted by id.
3. S pool: each S quest is added with probability `SChance` (0.2) unless the board has `NoS`.
4. Fill `BoardSlots - #S` = 9 slots: slots 1-3 (StarterSlots) are tier F (fallback to a higher tier pool if F is empty); remaining slots draw a tier by weight from `Tiers[t].Weight` over F/C/B/A, with the same upward fallback.
5. Result is sorted by tier order then `Order`.

`Quests.Window(t) = math.floor(t / 900)`, `Quests.SecondsLeft(t) = 900 - t % 900`. The client always passes `workspace:GetServerTimeNow()`.

### Quest state and lifecycle

- `LocalPlayer.Data.Quests.Active.<questId>` is a NumberValue: current progress (kills counted). The HUD tracker (`QuestTracker`) and board read it directly.
- `LocalPlayer.Data.Quests.Taken.<questId>` is a NumberValue holding the **window index** when the quest was taken. The board UI treats a quest whose `Taken` equals the current window as already done ("Done") - it cannot be taken again until the window rolls over (every 15 minutes).
- `LocalPlayer.Data.Quests.Completed.<questId>` is a NumberValue counter of total completions; the board sums these for "Quests completed: N".
- `LocalPlayer.Data.Quests.Pinned.<questId>` is a BoolValue (tracker pin).
- Progress counts only while the quest is active: killing a Slime with `SlimeSweep` active increments it; when `Active[id].Value >= Objective.Count` the server **immediately moves the quest from Active to Completed** and spawns a reward chest next to the player (verified live: `SlimeSweep` went 5 -> 6, disappeared from Active, `Completed.SlimeSweep` incremented, a chest appeared with `QuestName = "Slime Sweep"`).

### Miniboss and weekly quests

- Minibosses: `Quests.MinibossOffers(hour, boardId)` with `hour = Quests.MinibossHour(t)` (hour index, e.g. `499693`); `Quests.MinibossSecondsLeft(t)` counts down to the next hour; 3 slots per hour (`MinibossSlots = 3`); definitions flagged `Miniboss = true` (19: `MinibossLazy` Lv 11 at Town, `MinibossKodo` Lv 15 at Town, `MinibossTyrant` Lv 19 at Beach, `MinibossButcher` Lv 22 at Plateau, `MinibossMoonfang` Lv 24 at Plateau, `MinibossVorgath` Lv 34 at RootHalls, `MinibossBramwell` Lv 34, then floor 2/3 bosses `MinibossCairnWarden`, `MinibossRaiderCaptain`, `MinibossGlacius`, `MinibossRimefangAlpha`, `OasisMinibossVarkesh`, `OasisMinibossSunSphinx`, `MinibossAshenPatriarch`, `MinibossInfernalJailer`, `MinibossCerberus`, `MinibossMinotaurWarlord`, `BossOverlord`, plus disabled `MinibossKingCrab`). The boards list the bosses they can offer in `Boards[id].Minibosses` (Town: Kodo, Lazy; Beach: Tyrant; Plateau: Butcher, Moonfang; RootHalls: Vorgath). A miniboss quest that was taken this hour shows `Data.Quests.Taken[id] == -hour` (negative hour index), which is how the board knows it is done until the hour rolls over. They are taken with the same `Quests { Action = "Take", Id }` request (the board only warns about the recommended level). Minibosses spawn as powerful mobs in `Workspace.Alive.Mobs` with the matching `MobType` (e.g. `Kodo`, `Moonfang`, `Butcher`) and about **2200 HP**; `Services.Hurtbox.Sizes` lists custom hurtbox sizes for `Lazy` (13 x 7.5 x 10), `Kodo` (10 x 20 x 9), `Butcher` (10 x 10 x 9), `Bramwell`, `KingCrab`, `Tyrant`, `Vorgath`, `FireKing`.
- Weekly: `Quests.Weekly` = `{ Count = 3, WeekSeconds = 604800, Offset = 345600, ScaleFrom = 15, Tier = "S", Crowns = 6, Pool = { DealDamage, PartyDamage, OpenChests, Slayer, BossHunter, BoardWork, Wanderer }, Order = { ... }, Bosses = { Butcher, Moonfang, Lazy, Tyrant, Bramwell, Vorgath, Kodo } }`. Functions: `Week(t)`, `WeekSecondsLeft(t)`, `WeeklyOffers(week, band)`, `WeeklyGoal(id, week, band)`, `WeeklyText(id, goal)`, `WeeklyBand(level)`, `WeeklyMobHealth`, `WeeklyChests`, `WeeklyCrystalPick`, `WeeklyRewardText`. Pool kinds include damage dealt, party damage, chests opened, kills, minibosses killed, board quests finished, beacons visited. Rewards are Crowns per quest plus a crystal for all 3.

### Reward chests (`workspace.QuestChests`)

Chests are Models parented to `Workspace.QuestChests` with attributes: `ChestId` (uuid string), `OwnerUserId`, `OwnerName`, `QuestName`, `Tier`, `SpawnedAt` (server time), `TimeLeft` (starts at `ChestSeconds = 60`), `OpenedAt` (set on open), `Gone`, `Held` ("in combat"), `RevealOnLook`, `RevealedAt`, `Header`, `ChestDesign`, `ChestAssetId`, `ChestRevision`, `Height`, `Hinge`, `Mouth`, `GemPoint`, `Primaries`, `Reliquary`, `Winged`, `WingModelId`, `WingSourceId`, `Crystal`...

- The client `QuestChests` controller scans every 0.5 s for new models with a `ChestId`, builds labels and a `ProximityPrompt` named `QuestChestPrompt` (`ActionText = "Open chest"`, key O / ButtonX, `MaxActivationDistance = Quests.ChestReach = 12`, instant hold) on the chest's primary part.
- Pressing the prompt calls `sendOpen` -> `QuestChest` request `{ Id = chestId }` (optimistic "opened" prediction, reverted if the server replies `ok = false`).
- On success the server sets `OpenedAt`, plays the reward reveal (item card / crown shine) and removes the chest after a short while (or at `TimeLeft`).
- Chests with `RevealOnLook` first send `{ Id, Reveal = true }` when the player looks at them.

## Combat system

### WeaponController (client)

Exports: `AutoAimHalfAngle`, `CancelSwing`, `Equip`, `FaceAim`, `GetAim`, `Init`, `InterruptSwing`, `SwingActive`, `Unequip`, `Use`.

- `WeaponController.Use()` starts an M1 attack (swing) with the equipped weapon: checks block states (menu/creator/stun), gets weapon data from `Data.Weapons`, plays swing animations, and sends `WeaponRequest` requests (`Use`, then `HitConfirm` with `Targets`/`Token` or `HitMiss`; ranged weapons call `Fire` with `Origin`/`Direction`/`Token` and optionally `Burst` on impact).
- `Equip(standOut)` / `Unequip()` send `WeaponRequest { Request = "EquipLogic", Equip = ..., Force = ... }`.
- Aiming helpers `GetAim`, `FaceAim`, and a cone auto-aim (`AutoAimHalfAngle`) used by players.

### Skills controller

Exports include `Cast(skillId)`, `GetCooldown(skillId)`, `CanAfford(skillId)`, `GetOwned()`, `GetUnusable()`, `GetLevelLocked()`, `Has`, `GetBind`, `Bind`, `Unbind`, `SetReady`, `IsHidden`, `MoveSkill`, `SendCruelSunAim`, `Release`. `Cast(skillId)` sends a `CastSkill` request (or `WeaponSkill` for weapon-granted skills via `v4`) and applies `cooldown`, `reason` (`"NoAmmo"`), `message` from the reply. Skill data (`Data.Skills`) defines `Kind` (Active/Passive), `Toggle`, `Held`, `Tree`, `Art`, `Weapon`, `Cooldown`, `Damage`, `Heal`, `Arrows`, `GrantedBy`, `ClientOnly`, etc.

### The game's own AutoFarm (AutoM1 / AutoSkills)

`Modules.Controllers.AutoFarm` is the official "Fight on your own while you're away" feature. Its settings live in the Farming section of `Data.Settings`: `AutoM1` ("Draws your weapon, faces enemies in reach and keeps swinging"), `AutoSkills` ("Uses the skills on your bar when an enemy is in reach, as they recharge"), `AutoSkillsOff`, `AutoSkillsOn`, `AutoSkillsOrder`, `AutoSkillsStamina`, `AutoRejoin`.

How it works (decompiled + verified live):

- A `RunService.Heartbeat` connection runs only while `LocalPlayer:GetAttribute("AutoM1") == true` or `AutoSkills == true`.
- Every 0.25 s it scans `Workspace.Alive` recursively (skipping the `Players` folder) for Models that are not player characters, have no `AegisProtected`, `Owner` or `OwnerUserId` attribute, have a `Humanoid` with `Health > 0` and a `HumanoidRootPart`. Distance is `(root.Position - position).Magnitude - max(root.Size.X, root.Size.Z) / 2` and must be within `reach()`: **11 studs** for melee, or `math.min(Projectile.Range * 0.7, 110)` for projectile weapons (looked up from the equipped weapon in `Data.Equipment.Weapon` + `Data.Weapons.GetByName`).
- If no weapon is equipped (`StateService.Has("WeaponEquipped")` false) it calls `WeaponController.Equip(Stand.IsOut())` at most every 1.5 s.
- While a target is in reach it turns the character to face it (`HRP.CFrame = CFrame.lookAt(...)` when not shift-locked and not moving) and calls `WeaponController.Use()` every Heartbeat for `AutoM1`.
- With `AutoSkills` it tries one usable skill per 0.7 s (ordered by `AutoSkillsOrder`, respecting `AutoSkillsOff`, `AutoSkillsOn` for skills that default off, `AutoSkillsStamina` thresholds, `GetCooldown <= 0`, `CanAfford`, and `worthIt` - e.g. heals only below 70% HP) and calls `Skills.Cast(skillId)`. Failed skills get exponential backoff (2 * 2^n seconds up to 30).
- It is paused while the game menu is open, in the creator/slot menus, mounted, or in a "standing down" state.
- Verified live: setting `AutoM1 = true` through the Settings controller makes the character draw its weapon, auto-face the nearest mob and kill a Slime (8 HP) in about 2.5 seconds with no input at all; the quest progress increased immediately.

### Settings controller (`Modules.Controllers.Settings`)

Exports `Get(key)`, `Set(key, value, callback)`, `SetMany(list)`, `Redeem(code, callback)`, `Init()`.

- `Settings.Validate(key, value)` checks the type against `Modules.Data.Settings` definitions: `Slider` (0..1), `Toggle` (boolean), `Dropdown` (must be in `Options`), `Key` (bindable key code), `Pad`, `Layouts`, `SkillPicks` (string of `[%w_,]*`, max 240 chars), `SkillLevels` (`[%w_,:]*`).
- `Set` applies the value locally (`Data.Settings.<Key>` value and `LocalPlayer:SetAttribute`), waits 0.4 s (0 s for Keys/Pads), then sends `Settings { Action = "Set", Key = key, Value = value }` through NetRay; if the server rejects it, the old value is restored ("revert"). `SetMany` sends `{ Action = "SetMany", Values = { {key, value}, ... } }`.
- The Settings data module also applies side effects like `AutoAimMode` -> `LocalPlayer:SetAttribute("AutoAimMode", value)` and `GraphicsLow`, `BaseFieldOfView`, `InterfaceScale`.

Full list of the 66 settings keys observed on the live client: `MenuKey`, `AttackWarnings`, `CameraFollow`, `UILayouts`, `ItemMagnet`, `BarArt`, `MobVolume`, `FloorHudFx`, `DismountPad`, `EffectsShown`, `InterfaceVolume`, `Graphics`, `ShowMyPet`, `AutoSkills`, `AutoSkillsStamina`, `DrawPad`, `ShiftLockKey`, `InterfaceScale`, `SprintKey`, `LineageColors`, `InteractPad`, `AutoRejoin`, `HideOtherAuras`, `CameraShake`, `CombatVolume`, `DodgeKey`, `AutoSkillsOrder`, `WorldVolume`, `ShowPerformance`, `MasterVolume`, `DodgePad`, `AutoOpenChests`, `WorldBossCutscenes`, `MouseSensitivity`, `LegendarySpinWarning`, `BarTrail`, `DismountKey`, `SprintPad`, `FieldOfView`, `OverheadBars`, `ShowHitEffects`, `AutoSkillsOn`, `NoPlayerCollision`, `NPCVolume`, `HideOtherShadows`, `ShowShadows`, `TradeRequests`, `PvP`, `DrawKey`, `AutoSkillsOff`, `AnimatedHud`, `ChatPad`, `AutoM1`, `AttackPad`, `ScreenShake`, `ToggleSprint`, `ShowDamage`, `MenuPad`, `MusicVolume`, `AuctionAnnouncements`, `ShiftLockPad`, `ShowHitboxes`, `LootMessages`, `InteractKey`, `AutoAim`, `ShowOtherPets`.

Settings sections in `Data.Settings`: Controls, Gameplay, Farming, Display, Interface, Audio, Codes, Keyboard, Touch (icons + items with `Key`, `Label`, `Hint`, `Type`, `Options`, `Default`, optional `MinLevel`, `States`, `Own`). Gameplay highlights: `AutoAim` (`Off`/`Controller`/`Always`, bows lock on to the nearest enemy), `AutoOpenChests` ("On: your chests open by themselves as soon as they land...").

### Dodge and attack telegraphs

- **Dodge (client):** `Client` binds the Dodge key (`DodgeKey`, default F, `DodgePad` default ButtonB) through `Controllers.KeyBinds` -> `ContextActionService:BindAction("Dodge", dodgeAction, ...)` and `TouchControls.Bind("Dodge", dodgeAction)`. `dodgeAction` calls `MovementController:Dodge(getDodgeDirection())` with a direction string `"W"`, `"A"`, `"S"` or `"D"` (`getDodgeDirection()` returns `"W"` when the mouse is not locked/shift-locked, otherwise picks from `Humanoid.MoveDirection`). `W/A/D/S` are local vectors `(0,0,-1)`, `(-1,0,0)`, `(0,0,1)`, `(1,0,0)`; `"S"` (back dash) only works on builds with `Builds.CanDodgeBackward`.
- **Dodge (server):** `MovementController:Dodge` checks `DodgeCooldown` / `Stunned` states, stamina (`MaxStamina * 0.15`, halved out of combat, modified by `DashStaminaBonus`) and pending requests, starts a client-side `PlaneMover` dash (`runDodgeMotion`) and sends the NetRay request **`Dodge`** with `{ direction = dir }`. The server answers `{ allowed = true/false }`; when allowed it sets the `DodgeCooldown` state on the character and i-frames (`Character:GetAttribute("IFramesUntil")` in server time). `HitboxController.isAllowed` treats a target as `"dodged"` while `StateService.Has(char, "DodgeCooldown")` or `IFramesUntil > workspace:GetServerTimeNow()`. Cooldowns per direction come from `t5 = { W = 0.47, S = 0.88, A = 0.57, D = 0.57 }` (seconds, scaled by `DashCooldownBonus`).
- **Triggers from a script:** the touch button `PlayerGui.TouchControls.Root.Dodge` (a `TextButton` with `InputBegan`/`InputEnded` connections) calls `t3["Dodge"]("Dodge", Enum.UserInputState.Begin, input)` - firing those connections with a fake `{ UserInputType = Enum.UserInputType.MouseButton1 }` input and then the `InputEnded` connections triggers a real dodge (verified: `LocalPlayer:GetAttribute("LastDodgeAt")` is set, `DodgeCooldown` becomes true, stamina drops from 100 to 92.5, the character dashes ~14 studs).
- **Attack telegraphs:** the mob FX module `Client.FX.Mobs.AttackRing` draws a `Part` named `AttackRing` (transparent, anchored, `CanQuery = false`) inside `workspace.AttackRings` for every telegraphed attack. Payload fields it reads: `Model` (attacker), `Duration` (telegraph time), `Radius` or `BoxWidth`/`BoxLength`, `Offset`, `Position`/`Frame`, `Under`, `SentAt`, `Style`, `Unparryable`, `Pvp`, `Attacker`, `Hold`. The part's `Size` is the attack footprint in studs (a square or box, e.g. `60 x 60`, `26 x 26`, `36 x 36`, `44 x 44` for the Butcher) and its `CFrame` is on the ground at the attack location. In live tests the rings stayed in the folder for about **1.0-1.7 s** before the hit landed and the FX dissipated; standing inside a 60x60 ring for a full hit took the Butcher's attack from 200 HP down to 54 HP. `Client.FX.Mobs.MobTelegraph` adds a red `Highlight` + sparkles on the attacker for the wind-up (`Duration`, default 0.3).
- **Other warning helpers:** the `AttackWarnings` setting ("red rings where mob attacks are about to land") hides the rings when off; `Setting.OverheadBars`, `AttackRings` and `TelegraphDeath.Watch(model, callback)` are used around these effects.

## Mobs and the world

### `Workspace.Alive`

- `Workspace.Alive.Players` - player characters (SpawnService parents new characters here; `LocalPlayer.Character` points at them).
- `Workspace.Alive.Mobs` - a flat list of live mob Models named `<MobType>-<uuid>` (e.g. `Slime-b750162d-...`, `Wolf-a60ac16a-...`, `Boar-953630dd-...`, `Crab-...`, `Direwolf-...`, `Treant-...`, `Ghost-...`, `Zombie-...`, `Butcher-...`). Each has attributes `MobType` (string, matches `Data.Mobs`) and `Level` (number), plus `Humanoid`, `HumanoidRootPart` and usually a `Hitbox` part; Slimes have a `Body` folder and an extra `SlimeLandedAt` attribute while airborne/squashing.

Mobs are spawned around `ReplicatedStorage.QuestAreas.<MobType>.<MobType>_<Area><n>` Vector3Values (e.g. `Slime_Town1..7`, `Slime_Wide1..3`, `Boar_Forest1..3`, `Boar_River1..2`, `Wolf_Forest1..3`, `Wolf_Plateau1..2`, `Wolf_TownEast1..3`, `Direwolf_TownEast`, `Treant_Forest1..3`, `Crab_Beach1..4`, `Zombie_Graveyard1..4`, `Ghost_Wilds1..2`, `Butcher_Plateau`, etc.). Approximate level/HP examples observed: Slime Lv 1 8 HP, Boar Lv 3 29 HP, Wolf Lv 4 58 HP.

### Map containers (Workspace children at the time of research)

`Map`, `Temp`, `Alive`, `Spawns`, `TownSquare`, `LowerTown`, `LazyDave`, `LazyDaveSpot`, `LazyArena`, `SeaMerchant`, `WitchQuestTestStand`, `OrvynHome`, `QuestBoards`, `Beacons`, `QuestChests`, `Dungeons`, `VesperaCaves`, `Summons`, `Mounts`, `ForestGlade`, `ForestGladeWest`, `ForestPlateau`, `ForestSides`, `ForestCorner`, `Graveyard`, `Beach`, `BeachReef`, `TowerGrounds`, `ArenaPortals`, `FireKing`, `FireKingClearing`, `Aincrad`, `TestPlace` (includes `MobLab` showcase mobs), `CliffClimb`, `CharacterCreator`, `Companions`, `ShoulderPets`, `OrbitVanity`, `PartyMarkerAnchors`, `BeaconLight`, `SlimeTrail`, `AttackRings`, `MapBarrier`, `MapOuterWall`, `Terrain` and assorted VFX folders.

### NPCs and points of interest (floor 1, live positions)

| Target | Instance | Position (approx) |
| --- | --- | --- |
| Lazy Dave | `Workspace.LazyDave` (HumanoidRootPart); spot model `Workspace.LazyDaveSpot` | `(1594, 2.5, -171)` |
| Town merchant | `Workspace.TownSquare.merchant.Merchant` | `(1567, 6.2, -735)` |
| Blacksmith | `Workspace.TownSquare.blacksmith.Blacksmith` | `(1680, 7.4, -806)` |
| Sea Merchant | `Workspace.SeaMerchant.Merchant` | `(796, 5.1, 53)` |
| Beacon Town | `Workspace.Beacons.Town` (attribute `BeaconId = Town`) | `(1617, 3.9, -760)` |
| Beacon Beach | `Workspace.Beacons.Beach` | `(860, 3.8, 60)` |
| Beacon Plateau | `Workspace.Beacons.Plateau` | `(2380, 58.5, -40)` |
| Quest board Town | `Workspace.TownSquare.QuestBoard` | bbox `(1602, 8.8, -729)` |
| Quest board Beach | `Workspace.QuestBoards.Beach` | bbox `(804, 7.4, 63)` |
| Quest board Plateau | `Workspace.QuestBoards.Plateau` | bbox `(2409, 63, -76)` |

NPC name plates are `BillboardGui` instances in `PlayerGui` named `<Name>_Name` whose `Adornee` is the NPC's `HumanoidRootPart` (e.g. `LazyDave_Name`, `Merchant_Name`, `Blacksmith_Name`). `Workspace.OrvynHome`, `Workspace.WitchQuestTestStand` are placeholder models (`Note` attributes explain they are studio-only leftovers) and `Workspace.SeaMerchant.Merchant` is a blue copy of the town merchant that sells `Data.Merchant.Shops.Sea`.

## How the Lunarium script uses this

- **Auto Quests** requires `Modules.Data.Quests`, reads `Definitions`, `Boards`, `Offers(Window(serverNow), boardId)` for every board on the player's floor, and takes picked quests through the `Quests` request (`Action = "Take"`), teleporting within `BoardReach` of the right board first. It skips quests whose `Taken` equals the current window.
- **Killing** uses the game's own AutoFarm: the script flips `AutoM1` and `AutoSkills` on through `Controllers.Settings.Set` (and restores the previous values when stopped), then moves next to the nearest mob of each active quest's `Objective.Mob` type found in `Workspace.Alive.Mobs`. AutoFarm handles facing, weapon equip, swings and skills. Boss health is watched so tanky minibosses are not treated as stuck while their HP is dropping.
- **Minibosses** are included in the picker and in the take logic: `MinibossOffers(MinibossHour(serverNow), boardId)` for the boards on the player's floor, skipping entries whose `Taken[id] == -hour`.
- **Auto dodge** scans `Workspace.AttackRings` every 0.04 s; when an `AttackRing` part covers the player's position (checked with `CFrame:PointToObjectSpace` against `Size`), it teleports the character to a ground point outside every ring (raycasted, trying 8 directions at increasing distance), keeps quest teleports paused until the rings are gone plus 0.25 s, and then lets Auto Quests teleport back to the mob. If no safe ground point is found it falls back to the touch Dodge button callback (the game's own dodge with i-frames).
- **Chests** are opened with `QuestChest { Id = ChestId }` after moving next to the player's own unopened chests (`OwnerUserId == LocalPlayer.UserId`, no `OpenedAt`).
- **Teleports** resolve NPC instances live from `Workspace` (`LazyDave`, `TownSquare.merchant.Merchant`, `TownSquare.blacksmith.Blacksmith`, `SeaMerchant.Merchant`), boards from `Quests.BoardModels()` and beacons from `Workspace.Beacons`.

See the [Ascendia Online script page](/ascendia/) for the user-facing feature list.

> These notes are for **educational purposes and learning only**. Use at your own risk - we are not responsible for bans. Do not copy third-party game code into your own projects.
