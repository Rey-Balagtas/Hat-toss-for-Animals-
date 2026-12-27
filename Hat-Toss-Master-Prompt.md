# Hat Throw for Animals! — Master prompt

Act as the Roblox gameplay engineer, cinematic animator, UI designer and sound designer for my existing **Hat Throw for Animals!** project in `D:\hat toss`. Implement and playtest an original hat-catching sequence with the speed, escalating suspense and readable payoff of my supplied 34.2-second gameplay video, `C:\Users\reysi\Downloads\Knife_For_Animals.mp4`. Use the clip for timing and camera direction. Keep the characters, models, UI, effects and audio original to Hat Toss.

The moment I want players to remember is **the last half-turn of the brim**. A tiny cap leaves my hand, skips across the landscape, circles a creature that keeps getting bigger, then somehow fits it perfectly. The animal looks up, the cap drops over its eyes, and it nudges the brim up to grin at me. I should want to throw again just to see what the next animal does.

## Use my current skills to improve the existing hat game

**Hats are the entire mechanic.** Knife_For_Animals.mp4 supplies the rhythm, camera energy and contrast between throws and reveals. Keep the player wearing, throwing, collecting and equipping hats throughout. The catch happens when the spinning brim settles on the animal. Preserve that payoff in every mode.

1. Discover the skills installed at execution time. Read each relevant SKILL.md as its phase begins. Use roblox-project-intake and roblox-game-pipeline to recover the existing brief and identify unfinished work. Use roblox-dev-workflow and roblox-studio-mcp to locate the correct test place and check current Studio guidance.
2. Use video-tool:video-understanding when available to compare the supplied clip, HatToss-Showcase.mp4 and a fresh recording of the playable build. At release, chase, growth, landing and reward, compare screen position, speed, framing and sound. Identify the three most visible gaps and fix them. If footage is inaccessible, use the timing below and report the limitation.
3. Start with one complete Sun Chick throw. Use roblox-character-motion, roblox-characters-animation, roblox-physics and roblox-cinematics. Scrub the handoff from head to fingers, release, bank, orbit and final half-turn. Verify one continuous hat with no duplicates, floating grip or sudden position jumps. Use roblox-character-design to fit each brim around ears and horns. Give every body type a distinct response.
4. Use roblox-world-building, roblox-feel-audio-vfx and roblox-audio to keep the brim readable against terrain. Let the last stitch pull tight in near silence. Time the reward chord to the first frame of contact. Respect audio and reduced-motion settings.
5. Use roblox-input, roblox-ui, roblox-ui-mobile and roblox-ui-typography for targeting, rewards and the Hat Shop. Verify that the hat selected in the shop appears on the player, leaves their hand and lands on the next animal. Check touch, keyboard, mouse and controller.
6. Use roblox-networking, roblox-security and roblox-data-saves to preserve existing inventory IDs, saved hats and server outcomes. Follow one catch through placement, earnings, Wood purchase, training to Range 9 and the next throw. Skip, replay and reconnect must never duplicate a reward.
7. Use roblox-testing, roblox-performance and roblox-code-review before delivery. Run node build.mjs --check after building. Run the applicable tests in tests/ in their intended environments on disposable copies. Check 20 consecutive throws for leftover trails, sounds, camera changes and connections. Compare a fresh recording against the reference, fix the biggest remaining visible issue and retest. Separate new results from historical README results.

## Start in the existing project

Read README.md and inspect src/Rules.lua, Art.lua, Director.lua, Audio.lua, UI.lua, Play.client.lua, Game.server.lua and the build script. Work in the current source tree. Preserve the working game, saves, tutorial, targeting, training, plots, passive income, controls and existing settings. Keep legacy and the isolated preview separate. Build the playable place from source. Deliver the implementation and test results.

## Match this rhythm in a 34-second showcase

These are edit points for a two-catch demonstration. Gameplay stays interactive. Use Full mode for the showcase. Choose two preview records for the hero shots without changing anyone's live rewards.

| Reference time | What the clip does | Hat Toss direction |
| --- | --- | --- |
| 0–2.3 s | Skyward glint, low avatar angle, stark silhouette, explosive release | Open on the Star Cap flipping above the player's head against blue sky. Tilt down as they catch the brim, plant a foot on the yellow line and coil sideways. A stitched star lights up. Snap the wrist across the body and send the cap flying flat. |
| 2.3–4.5 s | Fast projectile chase through contrasting terrain | Chase just above and behind the brim. Keep the star in focus while trees and zone edges race past. Two curling threads stream from the seams. Bank with the cap as the animal enters the top third of frame. |
| 4.5–6 s | Contact, dust and a compact mystery form | The animal ducks playfully. The cap skims a tuft of grass and loops back. A ribbon of light winds around the animal into a soft, stitched hatbox shape. Leave ears or a tail poking out. |
| 6–9.5 s | Repeated growth pulses, rising camera, stronger rarity colors | Each completed loop pulls one stitch tight. The bundle swells, the ground ring expands and a size word pops. Move the camera back enough to make the growing animal dwarf the same trees. Stop at the rolled tier. |
| 9.5–11.5 s | Dark cutaway, glowing arcs, silhouette | Dim the field. A gold seam traces the outline of a huge pair of antlers. The hat floats above them, spins down to its last half-turn and hangs briefly in near silence. |
| 11.5–14.4 s | Gold creature reveal, confetti and readable reward | The brim lands between the antlers. Reveal a **Gigantic Gold Moss Stag** in warm sunlight. It lifts its chin, shakes gold flecks from its coat and tips the cap. Hold the result still. |
| 14.4–17.4 s | Multiplier cards race across the screen and lock | Match-cut from the star on the cap to a star-shaped selector. Slide embroidered luck patches underneath it. Decelerate to the actual server result, then tuck the selected patch into the top HUD. |
| 17.4–21.8 s | Faster second flight and growth sequence | Cut straight to the Midnight Topper in flight. Its purple lining draws a corkscrew through Cloud Canyon. Show the target briefly, then let the crown fold down like a magician's hat as the creature grows underneath. |
| 21.8–24.2 s | Violet sky, overhead vortex and second reveal | Look up from ground level. A violet thread draws a constellation overhead. The topper flips right side up and drops through the constellation. Its shadow crosses the animal's face just before contact. |
| 24.2–27.5 s | Cool blue rare creature, burst, name and odds | Reveal a **Gigantic Rainbow Moon Alpaca**. Its ears spring out beside the brim a beat apart. Moonlight runs through its wool. It blinks, hops once and poses. Keep the face and reward legible through the confetti. |
| 27.5–34.2 s | Horizontal shop tour over blurred gameplay, fade out | Open Hat Shop. Scroll from Star Cap to Midnight Topper with three large cards visible on desktop. Pause on an animated try-on, then match the spinning preview back to the opening sky shot or fade out. |

## Make each throw playable

Keep the existing Full throw clock of about 10 seconds plus the separate luck beat. The showcase can extend holds or cut between throws. Never force a shop visit or a second throw. For real gameplay, align the sequence with Director:shot as follows.

- **0–2.34 s** — Frame the face, fingertips and brim together. Move the actual worn hat into the throwing hand. Lead with hips, shoulder, elbow, then wrist. Keep the hand touching the brim until release. The planted foot, trailing arm and follow-through sell the force.
- **2.34–3.56 s** — Accelerate into a banked arc. Ease the camera from shoulder to chase view and widen the field of view from approximately 42° to 57°. Keep the hat roughly one fifth of the frame width. Scale the route to the real distance. A nearby chick gets a low grass skim. A distant animal earns a long vista.
- **3.56–6.32 s** — Transition continuously into orbit. Keep the camera on one side while the hat circles. Show the moving thread passing behind the creature, then in front. Ground the animal's feet as it grows. Let its eyes follow the hat. A Normal catch can bounce and settle without displaying a false upgrade.
- **6.32–7.64 s** — Open the stitched silhouette along its seam. Arc above the head, slow the spin, pause for roughly 0.15 s and settle precisely on Head.HatSocket. Make room for horns, ears and tufts. Reserve the full dark-sky treatment for exceptional outcomes.
- **7.64–10 s** — Trigger the finish on contact. Use a soft squash, spring, blink and species-specific gesture. Show name, size, finish, income per second and verified odds. Keep the winning pose clear for at least 1.2 s. Send one spark back to the player's head to restore their wearable while the caught animal keeps its fitted hat.

Quick mode needs its own readable 3-second edit. Give 0.45 s to the flick, 0.55 s to travel, 0.65 s to one loop, 0.35 s to landing and 1 s to the result. Keep Skip, replay, reduced motion and low effects functional. Restore camera, controls, HUD, wearables and temporary effects on completion, skip, death or reset.

## Give every hat a reason to exist

| Hat | Motion signature | Sound and landing |
| --- | --- | --- |
| Star Cap · STARSPIN! | Flat red disc, cyan stitched helix, bright star at the leading edge | Cloth snap, rising whistle, two-note star chime |
| Straw Skimmer · SUN SKIP! | Two shallow bounces over grass, scattering straw and pollen | Two dry taps, soft rustle as it settles |
| Bucket Hat · SPLASH LOOP! | Scoops an arc of blue droplets that fall back as a ring | Hollow pop, watery plink |
| Cowboy Hat · BRIM LASSO! | Wide tilted loop, gold cord spirals around the ground and pulls the brim home | Leather flick, boot tap, tiny bell |
| Midnight Topper · GRAND FINALE! | Folds into a violet line, vanishes, reopens overhead among stars | Reversed shimmer, brief silence, deep velvet thump and chord |

## Art, UI and sound

Use saturated studded terrain, stepped cliffs, chunky trees, clean skies and chunky, expressive creatures. Hold the horizon steady during the fastest flight. Use foreground posts and passing shadows to show speed. Keep the hat's crown, brim and emblem recognizable even with particles disabled. Use short trails, controlled bloom and a single expanding rim of light. Replace the reference's rapid full-screen flashes with local lighting changes. Reduced motion keeps a steady wide shot.

Use bold rounded lettering with a thick dark outline. Keep luck at the top, growth labels near the action and the animal name with earnings below its feet in screen space. Clear temporary labels before the final card. Put confetti behind text. Use tap-friendly shop cards with a large angled 3D hat, name, actual price and Buy, Equip or Equipped state. Support swipe, mouse and controller. Bind everything to the existing catalog.

Use an original bouncy electronic groove. Follow the reference's shift from dense effects during the throws to an exposed beat during the shop tour. Duck the music for the wrist snap, pitch each stitch higher, cut the rush of air just before landing, then pair a soft fabric thump with a bright reward chord. Play one tick per passing luck patch and a distinct lock sound. Avoid overlapping reward sounds or doubling the existing Starspin mix.

## Keep the result honest and test it

The server chooses the outcome once. The animation presents that result. Use the existing ×1–×6 luck, size tiers, finishes and income calculations. Display the final conditional odds once with the luck value. Never invent escalating denominators. Use NEW only when ownership data confirms it. The first real catch remains a Big Plain Sun Chick earning $3/s when placed. Show FIRST CATCH and give it a charming brim wobble. Any staged rare examples must read PREVIEW and grant nothing.

Rebuild with `node build.mjs` and run the project's tests. In Studio, check a nearby starter chick, a distant target, both showcase outcomes, every hat, a portrait phone layout, Quick, Skip during orbit, replay, reset and two players targeting the same creature. Confirm the hat stays visible, the brim fits, the result matches the server, income begins only after placement and the camera always returns. Report changed files, how to replay the showcase, verified checks and anything you couldn't run.
