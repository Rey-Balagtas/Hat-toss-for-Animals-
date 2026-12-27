# Hat Toss for Animals

Launch a spinning hat from the deck, time its drop, and watch the catch roll into a capsule. Each animal keeps the hat that caught it when you move it into your zoo.

## Play locally in Roblox Studio

1. In Studio, use **File → Open from File** (or Ctrl+O) to open **HatToss.rbxlx** from this folder. Open the place directly. No plugin, asset import, API access, publishing or build step is needed.
2. The edit view starts empty. The server builds the bases and terrain on join. Open **Explorer** and **Output** to watch startup.
3. Use **Play** (F5) so Studio creates a player and runs the LocalScript. **Run** alone won't start the player HUD.
4. You should spawn at your open pen gate facing the shared yellow deck wearing a red Starter Cap, with a cash counter and moving animals ahead. Stop with Shift+F5. **Studio progress lasts only for the lifetime of the local server.** If an older copy is already open, preserve any unsaved edits separately and reopen the generated file from disk.

If you prefer a fresh blank place, remove its baseplate and spawn location, then create the following scripts and paste in their full source. Names, classes and parents matter. Don't duplicate scripts in the supplied place.

| Source | Studio class | Explorer location |
| --- | --- | --- |
| src/Rules.lua | ModuleScript | ReplicatedStorage → Rules |
| src/MeshData.lua | ModuleScript | ReplicatedStorage → MeshData |
| src/Meshes.lua | ModuleScript | ReplicatedStorage → Meshes |
| src/Art.lua | ModuleScript | ReplicatedStorage → Art |
| src/Capture.lua | ModuleScript | ReplicatedStorage → Capture |
| src/Profiles.lua | ModuleScript | ServerScriptService → Profiles |
| src/Game.server.lua | Script | ServerScriptService → Game |
| src/Play.client.lua | LocalScript | StarterPlayer → StarterPlayerScripts → Play |

The server creates the Toss RemoteEvent in ReplicatedStorage. If there's no HUD, verify all eight paths and the first error in Output. The generated place already disables streaming for the long-range camera.

## First playtest

| Try this | Expected result |
| --- | --- |
| Enter the mint ring beside the Hat Shop or press **Train**. | Click, tap, hold or use **G** for automatic practice. Hits earn Range XP. Leave the circle to stop. |
| Stand on the yellow purchase pad. | Confirm a mannequin upgrade for more XP per hit and one Rainbow charge. The first costs $500. |
| Enter the gold strip or press **Throw pad**. | Aim with the mouse. Move the camera with W/S or the wheel. On touch devices drag to aim and use the left slider. |
| Click or press **Throw**, then click again to drop early. | Aim at the head. Body hits give 1× luck, head hits 2×, centered fits 5× and centered fits at 90% range or more 10×. |
| Try Q, T, G and E. | Q toggles Rainbow, T toggles Triple after unlocking the Cowboy Hat, G repeats throws at valid targets under the reticle and E leaves the deck. Rainbow costs one charge even on a triple or a miss. |
| Watch the capture reveal. | **Place in pen** starts income. **Keep in bag**, Space or waiting keeps the animal in inventory. E returns to the plaza. |
| Use **My pen → Pack**, then place the animal again. | Income pauses while the animal is in your bag. One 64 × 42 stud pen starts with six slots. Use **Next** in My pen to expand up to twelve slots. Each purchase adds three studs of depth. Bag holds 30 catches. **Free → Sure?** permanently releases a bag animal. |
| Return via **Throw pad**. Place several catches, then buy the $500 Bucket Hat in **Hats**. | Reach increases from 25 to 40 before training. Previously placed animals keep their caps. Buy hats in order and re-equip owned hats for free. |
| Arm a Clover in **Cards**, miss, train, then catch a new species. | The card survives misses and training. That successful hunt gets double mutation luck and uses one card. Discovering a species awards one Clover. Check **Index** for catch counts. |
| Try a Top Hat on a Rabbit and open **Index → View secret pairs**. | Magician's Rabbit unlocks, earns triple income and can be placed with its Top Hat. |
| Start a Studio **Server & Clients** test with two clients. | Players share one valley and plaza, with separate throwing marks, wallets and enclosures. Visit each other's bases. The cash leader gets a floating crown. Check the player list and both clients' Output. |

Use Studio's device emulator to check hold, drag, release, tap-to-drop and menu accessibility in landscape and portrait. Test under latency too. The server decides reach, drop timing, landing, inventory and payment.

## Progression and scope

- The Starter Cap starts at 25 studs. XP increases base range, then the equipped hat adds its listed range minus 25. The valley caps reach at 1,240. Existing strength converts to range levels. Each capture earns twice the square of its biome number in XP.
- Three and five consecutive Perfect Fits grant 1.25× and 2× luck respectively for 20 seconds. Every ten consecutive Perfect Fits, ten catches, ten range levels, mannequin upgrade or new species during an event awards one Rainbow charge. Rainbow adds 4× mutation luck and improves size odds.
- Start with two Clovers. Choose one card at a time. Clover, Comet and Eclipse multiply mutation luck by 2, 5 and 10 respectively. Every five range levels grant a Comet. A price on a card buys and arms one with zoo cash, scaled by the highest hat owned. Disarming keeps the card. One boost applies across a successful multi-catch throw. Boss hits are separate.
- The server grants the animal before the reveal. The approximate **1 in N** number is the reciprocal of the probability of that exact size and mutation for this catch, rounded to a whole number. It includes luck and event changes. It excludes aim, species, hat combos and duplicate chance. Rarity labels step up at 5, 20, 100, 1,000 and 10,000. Weight is estimated from the biome and size multiplier. Size and mutation both affect income.

- Twelve hats, fifteen biomes, 44 animal names, twelve mutation tiers, seven sizes and nine secret pairs. Rules.lua contains the catalog, payouts, movement, grade thresholds and trajectory. The optional Pirate Hat pair is absent.
- Cowboy steering, Top Hat duplication, Viking splash, Samurai piercing, Golden luck, Volcano area capture, Halo hover, optional triple landing, Black Hole area capture and Creation group capture are simplified gameplay effects. Triple Throw shares one flight with three landing checks. Black Hole uses a larger radius without physical pulling.
- A random Golden Rain, Giant Invasion or Rainbow Rush runs for 90 seconds every ten minutes. Every 30 minutes a two-minute Grasslands dragon appears with shared health across players. Participants earn contribution cash and have a 35% chance at a miniature if they have bag space. For quicker testing, temporarily set R.bossInterval to 150 in Studio's Rules before Play.
- Player list values show cash, income, perfect fits, hats and the highest size and mutation tier currently placed. Size is a tier, not physical weight.
- Wildlife, throw pose, projectile and cinematic effects run locally. Placed animals, bases and equipped hats replicate. The block models share some silhouettes. Scoring uses timed trajectories and ground coordinates. Sounds use a bundled ping whose availability may vary. There are no paid items, extra floors, mutation machines or premium training perks. Economy tuning and performance on mobile and full servers need playtesting.

## Saves and offline cash

Studio and unpublished places always use memory. The local server can restore a returning user with the same ID until that server shuts down. No live key is read or written in Studio, even with API access enabled.

In a published non-Studio server, Profiles uses the experience's `HatToss_Zoo_v1` standard DataStore. It saves cash, hats, XP, base range, mannequin tier, Rainbow charges, pen upgrades, animals, cards, index, combinations and counters. It rebuilds the pen models and recalculates income on load. The credited amount is the last saved pen rate × 25% × elapsed whole seconds, rounded down, capped at eight hours. A $20/s zoo earns $18,000 after one hour. Bag animals earn nothing.

Each join claims a 180-second lease via UpdateAsync. Saves renew it roughly every 45 seconds, with a final write on departure or shutdown. The server retries transient errors and refuses to replace an inaccessible, incompatible or locked profile with defaults. If a server crashes, recent changes since the last successful write can be lost. A new session may need to wait for the lease to expire. Offline time starts at the last successful snapshot. The save logic follows Roblox's [session locking guidance](https://create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing).

The live path has only been exercised with a simulated store. For a future isolated live test, place a known earner, keep another animal in Bag, leave cleanly, wait a measured interval and rejoin. Compare the welcome amount, balance, income, cards, training and original hats. Confirm a second immediate rejoin cannot claim the same interval twice.

## Source and checks

The chicken and Starter Cap use the geometry and palette from assets/Chicken.glb and assets/RedCap.glb. Each client creates seven shared mesh templates at startup. The build regenerates src/MeshData.lua from those two files. Before publishing, test mesh creation with the experience’s security settings and on target mobile devices.

Edit the source files in src and run `node build.mjs` from this folder to regenerate HatToss.rbxlx. The builder uses only Node built-ins and overwrites the generated place. Save any Studio-only edits separately or copy them back into src first. Run `node build.mjs --check` to detect drift.

With Lua 5.2, run `lua tests/run.lua` from the repository root. This includes tests/profiles.lua and tests/capture.lua. Local checks passed for parsing, landing grades, drop, all 44 species through the reveal stages, combinations, two simulated players, pen income, rejoin, purchases, card consumption, training, events, boss rewards, steering, probability totals, offline caps, outages, lease expiry, stale writes and lost responses. The tests use mock services and stand-ins for geometry. They cannot verify Studio deserialization, Luau engine behavior, actual input, camera framing, rendering, replication, live DataStore calls or audio.
