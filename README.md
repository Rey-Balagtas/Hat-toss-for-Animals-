# Hat Throw for Animals!

Open **HatToss.rbxlx** in Roblox Studio and press **Play** (F5). The world and HUD appear when the server and client run. The edit viewport starts empty. Studio uses memory for the current server only. The game requires no uploaded models, plugin or external code.

The original place, scripts, instructions and old tests are in `legacy/`. The original GLBs, PNGs and mesh utilities remain in `assets/`. The release uses procedural geometry. The isolated Starspin preview script and its fixed rewards are excluded.

## UI and collection controls

Open **Pen** to search by animal, size or finish. Press Enter or leave the field to apply the search. Cycle through All, Pen, Storage and Locked, or choose Top income. Swap shows only animals in the pen. At the Sell stall, check the selected name and lost income before confirming. Changing the selection or filters clears the confirmation.

**Daily** tracks today's three placements. **Index** shows silhouettes until discovery. The first Settings page controls music, sound effects, reduced motion and quick throws. Menus temporarily hide the Roblox chat overlay and restore its prior state on close.

See the Studio previews for the [HUD](VisualCheck/TossHUD.jpg), [hat shop](VisualCheck/TossShop.jpg), [daily tasks](VisualCheck/TossDaily.jpg) and [sale confirmation with test animals](VisualCheck/TossSell.jpg).

The 16 glossy PNGs in `assets/Hud` come from the supplied UI Icon Pack. The shared texture and stud pattern are created locally by `src/Skin.lua`. If editable images are unavailable, labels and gradients remain as a fallback. Verify image permissions in the intended published experience before release.

To replace icons, keep the slot order in `pack-icons.ps1` aligned with `src/Skin.lua`. Run `.\pack-icons.ps1` from the project root on Windows with Node 26, then rebuild. The normal build reads the checked-in compressed RGBA atlas directly.

## Character motion and map

The client samples 18 clips from the supplied Roblox Animations by fwjelaa archive. Both rigs have idle, run, hit reaction and four training variations. R6 adds walk, jump, fall and landing. R15 retains Roblox's airborne motion. The custom reach, windup, wrist release and follow-through use the same timeline as the flying hat. A successful placement or upgrade triggers a short cheer. Reduced motion leaves normal Roblox locomotion in place. [Watch a throw in Studio](VisualCheck/HatToss-Throw.mp4).

`src/Motion.lua` restores the last pose before animation evaluation and applies the new pose before simulation. It supports AnimationConstraint and Motor6D. The compressed tracks ship with the place. To rebuild them with Node 26 and tar, run `node pack-motion.mjs "path/to/Roblox-Animations-by-fwjelaa.zip"`, followed by `node build.mjs`. The packer reads keyframe JSON only.

The map follows the supplied Knife_For_Animals footage at 0:02–0:03 and 0:13. `src/Landmarks.lua` builds a grassy courtyard, a yellow checkered launch strip and 13 color bands along the 550-stud playable lane. The scenery beyond the last target extends the sightline only. Animal tunnels line up with crossing rows. The square stud pattern and sign colors draw on the Stud Simulator theme. A local adaptation of the model kit’s Bear Buddy stands by the hat shop. [Watch the map fly-through](VisualCheck/HatToss-MapPreview.mp4).

To verify in a disposable Studio client, run `tests/motion.lua` after spawn, then `tests/cinema.lua` while idle. The motion test creates temporary R6 and R15 rigs, samples every clip, compares repeated windup poses and checks joint restoration. The cinema test exercises the eight hats and interruption cleanup.

## How to play

Walk to the yellow line. The Sun Chick is selected on your first visit. The crosshair is a guide. Select an animal directly and use Throw to confirm. Pick a Sun Chick, Cotton Bunny or Dapple Calf. WASD moves the camera. Click an animal to select it, then click Throw or press Enter. On touch, swipe to pan, pinch to zoom and tap to pick before pressing Throw. On controller use the D-pad to select, triggers to zoom and A to confirm. Click another animal to change your selection. Q, Back or B cancels targeting. Skip becomes available after the server commits a result.

Follow the arrows to your own green gate. Use E, the on-screen action or X to place your animal. Buy Wood for $1 at the yellow stand and step into the blue training ring. Tap, click or press A for a short 2× speed boost. Stop after five hits to reach Range 9. Return to the line to select a bunny or chick. Only placed animals earn.

Manage animals at your gate. Use the left stall for purchases and the right stall for sales. Use Settings to toggle music, effects, reduced motion or Quick. Turn Quick off for Full. The second settings page has odds, low effects and a replay of the most recent catch this session. Hat previews and replays only change local presentation.

## Field and luck

The collection has eight hats and eighteen species. Try Frog Hood, Comet Visor and Solar Crown from the last three shop cards. Hat powers change the throw presentation. All hats use the same reward table.

| Region | Range gate | Animals |
| --- | ---: | --- |
| Daisy Downs | 4 | Sun Chick, Cotton Bunny, Dapple Calf, Honey Bee |
| Maple Market | 27 | Acorn Pup, Red Fox, Moss Stag, Cinnamon Cat |
| Glacier Bay | 65 | Snow Puff, Ice Penguin, Polar Cub, Frost Seal |
| Cloud Canyon | 120 | Sky Lamb, Star Crane, Moon Alpaca |
| Sunset Isles | 149 | Rose Axolotl, Mango Toucan, Sun Dragon |

Range gates unlock regions. The selected animal must also be within your throwing distance. Check the number over a locked target. The first catch uses a separate guaranteed Big Plain roll.

After the first catch, confirm when the timing bar enters green to move up one luck tier, capped at ×20. Reduced motion replaces the moving bar with a text cue. An ordinary throw still catches an eligible, available target. The server checks the timing and resolves simultaneous claims.

| Base luck | ×1 | ×2 | ×3 | ×4 | ×5 | ×6 | ×8 | ×12 | ×20 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Before timing bonus | 46% | 24% | 14% | 7% | 4% | 2.5% | 1.5% | 0.8% | 0.2% |

Luck multiplies the relative weights of upgraded sizes and finishes. The approximate odds on a catch are for its size and finish given the displayed luck. Income begins after placement.

## Release map

| File | Studio location | Purpose |
| --- | --- | --- |
| src/Rules.lua | ReplicatedStorage/Rules | Prices, species, routes, odds, tutorial and range |
| src/Art.lua | ReplicatedStorage/Art | Procedural hats, wearables, animal models and sockets |
| src/Audio.lua | ReplicatedStorage/Audio | Audio IDs, groups, mixing and cleanup |
| src/Director.lua | ReplicatedStorage/Director | Entry, training, growth, orbit, camera and recovery |
| src/UI.lua | ReplicatedStorage/UI | HUD, picker, menu viewports, training and reveal |
| src/Profiles.lua | ServerScriptService/Profiles | Version 2 saves, migration, leases and offline settlement |
| src/World.lua | ServerScriptService/World | Plaza, plots, residents, five regions, islands, shops and boards |
| src/Game.server.lua | ServerScriptService/Game | Validation, claims, training, money, roster and purchases |
| src/Play.client.lua | StarterPlayer/StarterPlayerScripts/Play | Controls, modes, field visuals, prompts and menus |

Runtime objects include Workspace/HatThrowWorld with Plaza, Plots and AnimalField, ReplicatedStorage/Toss, PlayerGui/HatThrowUI, client LocalAnimals and transient LocalShot. Lighting uses brightness 2 and global shadows. Streaming is disabled. The local place has MaxPlayers 6, six server admission slots, six pens in a single row behind the spawn, six centered lanes and three personal starter choices per player. Each pen still starts with eight animal slots. Roblox confirmed serverSize 6 for place 72520588387049. Audio changes were saved to Roblox Studio version 3. Publish the saved version to update live servers.

Build with Node using `node build.mjs`. Use `node build.mjs --check` for an exact source comparison. Close the disk place before rebuilding to prevent stale Studio edits from overwriting the build.

## Persistence and tuning

The existing HatToss_Zoo_v1 store and user_<id> keys are retained for published servers. Version 2 adds carried records, the new economy, settings and daily progress. Migration retains a legacy snapshot, cash, old animal names and income. Old unsupported shapes, sizes, finishes and hats are mapped into the new roster. Older clients do not understand version 2. Test on a separate unpublished copy or staging experience with synthetic records before a production rollout. Studio bypasses live data stores.

The server saves the pending catch before presentation, periodically saves at about 55 seconds and saves on exit and shutdown. Storage holds 30 and pen capacity increases from 8 to 16 by twos. Offline earnings use 25% of the placed rate for at most eight hours. Prices and thresholds are editable in Rules.

## Starspin Studio Kit

In Hats choose Star Cap and press Starspin! for a 14.5-second Huge Gold Sun Chick practice throw at ×6. The preview shows +$24/s and leaves the player’s profile untouched. Ordinary catches use the server result. The full throw releases at 2.04 seconds, hits at 4.52 seconds and reveals the animal at 11.32 seconds. Quick condenses the sequence to three seconds.

For the original isolated kit scene, open StarspinPreview.rbxlx and press Play. The preview ran to Replay in Studio. Original kit files are under assets/Starspin. Rebuild the separate place with `node assets/Starspin/build.mjs`. This also reads the Starspin audio ID from src/Audio.lua. The copy in assets/audio matches the supplied WAV byte for byte.

## Audio

All 17 WAV files in `assets/audio/` were uploaded to the personal owner and wired into Audio.lua. Studio loaded all 17 and played the lobby loop. Rebuild after editing. Empty entries are silent. Music, Effects and Ambience use separate SoundGroups. The supplied Starspin.wav is reserved for a full matching Star Cap Huge Gold chick sequence. The other cues cover variable timing. Run `node assets/score.mjs` to regenerate the 116 BPM lobby, thinner aim loop and 14 individual cues. It leaves the supplied mix intact.

## Expanded build checks

Use a disposable Studio copy. Run `tests/collection.lua` on a client for all 144 socket checks. `tests/cinema.lua` covers eight hats and interrupted shots. `tests/economy.lua` includes all nine luck tiers, catalog growth and version 2 save recovery. The six-player session timed out with three clients ready in the expanded build. A two-client run completed both first catches and placements. A separate two-client race returned one winner, one retry and one pending reward.

## Earlier build verification

- Studio Play with scripted inputs and direct UI interactions completed the first two catches. The first chick earned $3/s, Wood cost $1, five hits reached Range 9 and Stop held it. The selected Cotton Bunny raised the combined rate to $7/s on the manual run. A separate run exercised Skip and placement.
- The Studio iPhone 7 landscape simulation exercised focus, touch confirmation, reveal, placement, purchase and training. Xbox simulation checked 1920 × 1080 layout with keyboard and mouse input. A physical gamepad, portrait devices and sustained low-end hardware performance remain unverified.
- `tests/economy.lua` runs in Studio Edit with a mock store. Passed the $24/s and 1 in 73 example, first gift, session exclusion, pending reconnect, lost replies, save outage, migration, offline cap and $21,600 one-hour payout. Production DataStores were not touched.
- `tests/loop.lua` temporarily replaces Play on a disposable test copy. It checks duplicate requests, the tutorial, training stop and a second catch. `tests/roster.lua` uses a temporary fixture with $50,000, Range 9, Wood, eight $3/s pets with string IDs 1–8 and carried ID 9. Passed storage, swap, lock, sale protection, duplicate sale, visitor rejection and one 8 → 10 expansion.
- `tests/director.lua` runs on a spawned idle Studio client. Twenty accelerated timelines exercised Normal Plain, Huge Gold and Gigantic Rainbow, growth labels, socket alignment, shot cleanup, camera mode and FOV. Of 1,300 sampled orbit and payoff cap positions, zero were off screen or obstructed. These are sampled projections, not an exhaustive clipping, memory or event-handler audit. The live first throw also passed 294 sampled frames after a ledge camera correction.
- `tests/fullSession.lua` ran six full simulated clients with the game scripts. All six completed the first cinematic and placement. Studio reported a cap of 6, six occupied plots and $18/s combined.
- `tests/multiplayer.lua` is a Studio edit-mode plugin test harness. It temporarily replaces scripts on a test copy, uses StudioTestService with six simulated clients and restores the originals. The race produced one winner, five retries and one pending record. Cross-plot actions were rejected.

### Two-player manual check

1. In a test copy use Server & Clients with two clients. Complete the chick tutorial independently and train both players to Range 9.
2. Enter both lanes and select the same ordinary chick in quick succession. Expect a single catch and a refreshed picker for the other player. Verify independent cameras, then let the other player target a replacement.
3. Try each other's purchase pad, training ring, placement and roster actions. Only the owner's controls should work. Revisit each home gate and compare the income signs with the HUD.
4. Reset while carrying and place once. Test reconnect and offline settlement against isolated staging data before release.

### Cinematic showcase

Press Play and choose Hats → Showcase. The 34.2-second sequence follows the supplied gameplay recording with two staged throws, a luck roll during flight and a tour through all eight hats. The Star Cap catches a Gigantic Gold Moss Stag and the Midnight Topper catches a Gigantic Rainbow Moon Alpaca. Both are local previews. Skip or Q ends the tour. Select individual cards to preview, buy or equip. Turn off Quick in Settings for full-length ordinary catches. The center reel shows the server multiplier on ordinary catches. Nine reels fit on desktop and five on narrow phones. Watch the two staged catches in [the Studio recording](VisualCheck/HatToss-Throw.mp4).

Run `tests/cinema.lua` in a disposable idle Studio client to exercise every hat, the studded hatch egg, rare silhouette, confetti, final socket and cleanup during a cutaway. Check the final soundtrack and hand placement on your preferred avatar before publishing.
