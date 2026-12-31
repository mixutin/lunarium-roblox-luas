# Fisch New Years 2027 update: Boomer's supplies and all 6 Launch Tube locations

*Posted 2026-12-31 - first post in our Fisch New Years 2027 update series*

The Fisch New Years 2027 update went live on **December 31, 2026 at 17:00 UTC** and runs until **January 9, 2027 at 17:00 UTC**. The first quest from **Boomer** in Moosewood is **The Workshop Accident**: Boomer blew up his own workshop and his Firework Supplies landed in the sea around three islands.

This guide covers exactly how to get all three quest items from Boomer's first quest: **Gunpowder Pouch** at Roslit Bay, **Fuse Spool** at Sunstone Island and **Shell Casings** at Terrapin Island. It also lists all **6 Launch Tube locations** for the next quest, **Tube Hunt**, and how the Lunarium Fisch hub's new **Auto Tube Hunt** does it for you. We pulled the quest data from the new update dump and then verified the catches, drops and Tube Hunt live on a real client.

> **Note:** every one of the three items is a random bonus catch while fishing in the right area. You do not need a special rod, bait or the Firecracker bait for this quest. Just fish in the correct spot until each counter reads 1/1.

## Quick answer

| Quest item | Where to fish | What to do | Our live test |
| --- | --- | --- | --- |
| **Gunpowder Pouch** | Roslit Bay | Fish in the inner bay by the Roslit Hamlet docks, not the outer ocean | Dropped on the 5th bay catch |
| **Fuse Spool** | Sunstone Island | Fish from the shore near the Sunstone spawn/dock into the water | Took a longer session; keep casting |
| **Shell Casings** | Terrapin Island | Fish from the west beach near the Terrapin spawn into the water | Dropped on the 1st catch |

All three items are real quest items in your inventory. They are **Limited**, **untradeable**, cannot be put in storage and you can only hold one of each. Once all three objectives are checked, go back to **Boomer** in Moosewood and talk to him to finish the quest.

## Step 1: Start The Workshop Accident

Boomer is in **Moosewood** as part of the New Years 2027 event area (live position around `370, 134, 218`). Talk to him to get **The Workshop Accident**. The quest has three objectives:

- Fish up the **Gunpowder Pouch** at Roslit Bay
- Fish up the **Fuse Spool** at Sunstone Island
- Fish up the **Shell Casings** at Terrapin Island

The quest expires with the event on **January 9, 2027 at 17:00 UTC**, and the next quest in Boomer's chain unlocks only after you finish this one.

## Step 2: Gunpowder Pouch at Roslit Bay

Travel to **Roslit Bay** (west of Moosewood) and fish in the **inner bay by the Roslit Hamlet docks**. This is the water where you catch Roslit Bay fish such as Clownfish, Pufferfish, Ribbon Eel, Blue Tang and Butterflyfish.

- **Live test spot:** we stood at about `-1494, 135, 636` and faced north into the water.
- **What happened:** the pouch dropped on our **5th catch in the bay**, alongside a Translator Core. Earlier catches were Common Crate, Ribbon Eel, Pufferfish and Clownfish.
- **Important tip:** do not fish in the surrounding ocean. A spot on the outer Roslit shore (around `-1436, 134, 742`) only produced Roslit Bay Ocean fish (Haddock, Sea Bass, Mackerel, Mullet, Cod) and gave no quest item in 9 casts. As soon as we fished inside the inner bay, the pouch arrived within a few catches.

When the pouch is added to your inventory, the quest tracker changes from `0/1` to `1/1`.

## Step 3: Fuse Spool at Sunstone Island

Go to **Sunstone Island** and fish from the shore near the spawn/dock area into the water. This is the Sunstone pool with Longtail Bass, Red Tang, Sweetfish, Glassfish, Trumpetfish, Wiifish, Voltfish, Chinfish and similar fish.

- **Live test spot:** we stood at about `-1056, 138, -1132` and faced east into the water.
- **What happened:** the Fuse Spool took much longer than the other two items in our run. Manual test loops had a long dry streak, then the Lunarium Auto Fish caught it after 4 fish in about 27 seconds. The catch before it was a Sweetfish.
- **Other catches seen there:** Longtail Bass, Red Tang, Communication Circuit, Sweetfish, Trumpetfish, Wiifish, Glassfish, Voltfish, Chinfish, Mahi Mahi, Exalted Relic and Quality Bait Crate.
- **Tip:** the drop is random and the exact percentage is not in the client files, so do not give up after a few casts. If you are catching Sunstone fish, you are in the right place.

## Step 4: Shell Casings at Terrapin Island

Go to **Terrapin Island** and fish from the **west beach near the Terrapin spawn**, facing the water on the west side of the island.

- **Live test spot:** we stood at about `-270, 142, 1950` and faced west into the water.
- **What happened:** the Shell Casings dropped on our **very first catch** at Terrapin, after about 6.6 seconds, alongside a Largemouth Bass.
- **Tip:** the west beach sand is at about `y = 138`, while the water starts just west of `x = -280`. Standing on the slate rock in the water is not reliable; stay on the sand and cast west.

## Step 5: Bring the supplies back to Boomer

Once all three objectives read `1/1`, your quest is not handed in yet. The completed description is **"Bring the supplies back to Boomer."** Go back to **Boomer** in Moosewood and talk to him. He takes the three items, finishes **The Workshop Accident** and starts the next quest, **Tube Hunt**.

In our live test, right after catching all three items:

- Quest objectives were `1/1`, `1/1`, `1/1`.
- All three items were still in the inventory (`Gunpowder Pouch = 1`, `Fuse Spool = 1`, `Shell Casings = 1`).
- `Tube Hunt` was still `NotStarted` at that point; the completed quest says to bring the supplies back to Boomer, and talking to him is the hand-in step.

## How to catch the supplies faster

- **No special bait needed:** we had `Firecracker = 0` in the inventory and used Heaven's Rod with normal fishing. The quest items came anyway.
- **Stay in the right sub-area:** for Roslit Bay especially, the inner bay by the docks worked while the outer ocean spot did not drop the pouch in 9 casts in our test.
- **Check the fish you are catching:** Clownfish, Pufferfish and Ribbon Eel mean you are in Roslit Bay. Longtail Bass, Red Tang and Sweetfish mean you are in Sunstone. On Terrapin, stay on the west sand and keep casting west.
- **Use Auto Fish + Auto shake:** with the Lunarium Fisch hub, turn Auto Fish on with the Blatant preset and Auto shake enabled. The hub clicks the game's SHAKE button during the bite shake phase, so each catch takes a few seconds instead of waiting around 15 seconds per fish.
- **About the SHAKING pill:** the hub HUD only says **SHAKING** while hub Auto Fish is actually running and clicking the SHAKE button. If Auto Fish is off, the pill says "shake off" even when the game's SHAKE button is on screen. The game's SHAKE button itself appears during the shake phase (rod state 6) and disappears when the fish is hooked (state 7).

## The full Boomer questline (New Years 2027)

The quest chain is `NewYears27/Boomer`, sequential, and expires on January 9, 2027 at 17:00 UTC. Here is the whole chain from the update dump, including rewards:

| # | Quest | What to do | Reward |
| --- | --- | --- | --- |
| 1 | **The Workshop Accident** | Fish up the Gunpowder Pouch at Roslit Bay, Fuse Spool at Sunstone Island and Shell Casings at Terrapin Island, then return to Boomer | None (unlocks Tube Hunt) |
| 2 | **Tube Hunt** | Find 6 Launch Tubes scattered around Moosewood (all locations below), then tell Boomer | 25x Firecracker bait |
| 3 | **A Splash of Color** | Bring Boomer 3 fish that each have a different mutation | None |
| 4 | **The Test Launch** | Light the test firework | Random Fisch Fireworks |
| 5 | **The Festival Committee** | Hang 8 Festival Banners around Moosewood and complete the Festival Baker side quest | 1,000 Peppermints |
| 6 | **The Grand Finale** | Set up Boomer's fireworks at the 3 launch spots along the docks | None |
| 7 | **Light It Up** | Light the main fuse and start the show | **Countdown Caster** rod, 5x New Year Nessie Firework, 50x Firecracker bait |

For **The Festival Committee**, the Festival Baker in Moosewood wants **5 Cookies** of any kind (Sugar Cookie, Molasses Cookie, Heart Cookie or Cookie). She stands in the Moosewood New Years area near Boomer and is part of the same event.

### Tube Hunt: all 6 Launch Tube locations

After you hand in the three supplies, Boomer starts **Tube Hunt**: "Find the Launch Tubes scattered around Moosewood (0/6)". All six Launch Tubes are in **Moosewood**. You can pick them up in any order; each one has a **Pick up** prompt and counts as soon as you are within about 8 studs and press it.

These are the six live positions from the December 31, 2026 game data (rounded to the nearest stud):

| Tube | Coordinates (X, Y, Z) | Where to look |
| --- | --- | --- |
| **Launch Tube 1** | `436, 148, 204` | North side of Moosewood, by the chest and banner near the doorway |
| **Launch Tube 2** | `504, 148, 290` | South-east side, next to a snow pile near the Angler's hut |
| **Launch Tube 3** | `606, 161, 257` | Far east side, by the crew screen and timer |
| **Launch Tube 4** | `402, 132, 332` | South-west side, near Callie |
| **Launch Tube 5** | `582, 161, 206` | East side, by the poster, banner and chest |
| **Launch Tube 6** | `462, 149, 254` | Right by the Fish Market in the centre of Moosewood |

Once all six are picked up, the quest reads **6/6** and says **"Tell Boomer you found his Launch Tubes."** Go back to **Boomer** in Moosewood and talk to him. He takes the tubes, gives you **25x Firecracker bait**, finishes Tube Hunt and starts the next quest, **A Splash of Color** (bring Boomer 3 fish that each have a different mutation).

We verified this live from 1/6 to 6/6: all five remaining tubes were picked up with their prompts, and after returning to Boomer the quest completed and **A Splash of Color** became the active quest.

### Auto Tube Hunt in the Lunarium Fisch hub (v1.7.0)

The Fisch hub now has a **New Years** tab with **Auto Tube Hunt (find all 6 + hand in)**. It is an active automation toggle, so it never starts by itself from a saved config.

- Reads **Tube Hunt** through the game's `QuestShared` module and checks which of objectives `1-1` to `1-6` are already done.
- Skips tubes you already collected; for each remaining tube it teleports next to the tube, waits for the Moosewood map to stream in, fires the **Pick up** prompt and waits for the quest counter to tick.
- Shows **Status** and **Tube Hunt progress** live, with a `TUBES` badge on the on-screen pill and a STOP button.
- When all 6 are found it returns to **Boomer** and talks to him to hand in. The **Hand in to Boomer after 6/6** toggle is on by default, and `A Splash of Color` starts right after the hand-in.
- If Tube Hunt is not active (for example you have not finished The Workshop Accident yet), it tells you and switches itself back off instead of running.
- Launch Tube locations are also listed in the **Launch Tube locations** section of the New Years tab.

Live test of the hub automation: started at **1/6** with Launch Tube 1 already collected, picked up Launch Tubes 2, 3, 4, 5 and 6 in order, returned to Boomer, handed in the quest and ended with **Tube Hunt complete** on the first run. API: `StartTubeHunt()`, `StopTubeHunt()`, `RefreshTubeHunt()` and `NewYears` on `getgenv().LunariumSpace`.

## What else is in the New Years 2027 update

The dump has a lot more than the first quest. Here are the main pieces for the rest of the event series.

### Countdown Caster rod

The headline reward for finishing Boomer's entire questline (the final quest **Light It Up**).

- **Stats from `library.rods`:** Luck 127, Lure Speed -27, Strength 2,027,000, Line Distance 27, Resilience 27, Control 0.27, Progress Efficiency 0.27.
- **Ability:** counts down from 10 as you reel. Every valid bar direction change ticks the counter down. At 0, 7 fireworks burst across the bar and stun the fish for 2 seconds, and the burst adds about 15 progress.
- **Passive numbers:** Countdown 10, break threshold 0.2 s, count threshold 0.7 s, cooldown 2 s, 7 fireworks at 0.15 s intervals, 2 s stun, 15 total progress.
- **Mutation:** all fish have a 25% chance to be **Countdown** while using it.
- **Journal hint:** "Obtainable during New Years." It is unpurchasable and only comes from the final Boomer quest.

### New Year Nessie

The new limited fish, woken by Boomer's firework show.

- **Requirement:** finish `NewYears27_07_MainFuse` (the final Boomer quest) first. The hint says: "Help Boomer put on his firework show first; she's drawn to wherever anglers are celebrating together!"
- **Stats:** Limited, 20,000-40,000 kg, base value 20,270 C$, 20,270 XP, Winter, Clear weather, favourite bait Truffle Worm, favourite time Night. It announces in chat.
- **Odds from `EventConfig.NewYears27`:** the config lists first-catch odds `0.0066667` (about 1/150), base catch odds `0.001` (0.1%), and group catch odds from `0.001` up to `0.01` (1%) depending on how many players are fishing together.
- **Passive:** counts down from 10 and fires 7 fireworks across the bar. Fireworks that hit your bar reduce progress by 5, so move your bar away from them.
- **Celebration buff:** the status-effect module has a **Celebration** effect that boosts Luck, New Year Nessie chance and Progress Speed while fishing near other players. This matches the hint's "celebrating together".

### Firecracker bait

A new limited event bait used by the Firecracker passive.

- **Stats:** Lure +15, Luck +90, Resilience +15, Disturbance +1, Limited rarity, Mutation "Firecracking".
- **Passive:** every 5-6 seconds it launches a firework slash that gives +2 progress and stuns the fish for 0.25 seconds.
- **Sources:** chance from Bait Crate, Tropical Bait Crate and Quality Bait Crate (the event config lists Firecracker values 1 / 1 / 5 for those crates, with one bait per roll), plus 25 from Tube Hunt and 50 from Light It Up.

### Fireworks and Boomer's shop

Boomer's shop sells 7 display fireworks for **2,500 C$** each, all Limited:

- Fish Skeleton Firework
- C$ Firework
- Fishing Rod Firework
- Megalodon Firework
- Kraken Firework
- Fisch Logo Firework
- 2027 Firework

The **New Year Nessie Firework** is a separate unpurchasable firework item; you get 5 from the final quest. The old **New Years Firework** and **New Years Firework Rocket** entries still exist in the item library but are unpurchasable or untradeable legacy items.

### New Year's Exclusives spin

The event has a **New Year's Exclusives** spin costing **1,000 Peppermints** per roll, with a **250 Peppermint** refund if you roll a duplicate. The reward table from `EventConfig.NewYears27`:

| Reward | Type | Chance |
| --- | --- | --- |
| Party Hat | CompanionHat | 35% |
| Super Sparkler | Lantern | 25% |
| Disco Ball | Bobber | 18% |
| Balloon Husky | CompanionSkin | 12% |
| Sparkler Rudolph | CompanionSkin | 7% |
| Golden Hour | RodSkin | 2% |
| New Year's Wishkeeper | RodSkin | 1% |

### Message in a Bottle

A new one-time item, **New Years Message in a Bottle**, costs **500 C$**. You pick one fish, write a message up to 200 characters and throw the bottle from the Moosewood docks. The fish is gone until next New Year's and comes back with the **Vintage** mutation. You can only send one bottle and cannot take it back.

### Event dates and config

From `EventConfig.NewYears27`:

- **Event active:** `StartsAt` December 31, 2026 17:00 UTC, `ExpiresAt` January 9, 2027 17:00 UTC.
- **Reward window:** `RewardStartsAt` December 31, 2026 23:00 UTC, `RewardExpiresAt` January 2, 2027 05:00 UTC.

## Summary

1. Talk to **Boomer** in Moosewood to start **The Workshop Accident**.
2. Fish in the **inner bay at Roslit Bay** until the **Gunpowder Pouch** drops.
3. Fish the shore at **Sunstone Island** until the **Fuse Spool** drops.
4. Fish the west beach at **Terrapin Island** until the **Shell Casings** drop.
5. Return to **Boomer** to hand in all three and unlock **Tube Hunt**.
6. Pick up the 6 Launch Tubes around Moosewood at the locations above (or use the hub's **New Years -> Auto Tube Hunt**), then talk to **Boomer** again to finish Tube Hunt and start **A Splash of Color**.

That is the first two quests of the New Years 2027 event done. Keep an eye on the blog for the next posts in this series, where we will cover the rest of Boomer's questline, the Countdown Caster and the New Year Nessie hunt in detail. Raw numbers, tube coordinates and remote names from the same dump are in the [Fisch technical notes](/dev/decompiled/fisch/).
