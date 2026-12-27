# Hat Toss visual pass

Roblox Studio saved place 83296423525674 to Team Create version 4. No publish action was taken. The change is a single LocalScript at StarterPlayer → StarterPlayerScripts → HatVisualPass. The nine original scripts remain in place. The pass waits for the generated field, plots and HUD. It adds Workspace → MapVisuals on the client, styles existing surfaces and HUD elements and creates one bloom and one color correction effect where absent. The layout and interaction logic remain in World, Game and Play.

## Artwork

- Stud Texture 7447638611 resolved in Studio to 7447638591. Play mode loaded the image successfully. Classic stud 18878366001 was inspected as an alternate. The Studded Part Pack 15360499505 was inspected, then original noninteractive trim was used for an exact fit.
- Lemon’s Stud/Retro Tree Pack 1, 17118974827. Only Small Birch and Dogwood Part geometry was reconstructed from dimensions, transforms and colors. Custom simple crowns and the existing palms cover the other terraces.
- Flowers Pack 15522563459. Used mesh 1683223509 and image 1683288419. Both loaded successfully in the online Studio playtest.
- The 150-icon pack was unavailable. Existing hat, book, bunny and gear artwork was retained. The cash and range badges use text and shapes. The optional nature pack was skipped because ownership could not be verified. No purchases, imported scripts, remote events or new gameplay effects.

## Checks

Compare.jpg and Compare.mp4 show the original on the left and the upgrade on the right. The centered, wide and reverse views use a fixed test camera in a disposable Studio copy. Original.mp4 and Upgraded.mp4 include a return to the regular camera. The camera driver is absent from the online place.

Both matched sweeps logged 328 frames in about 5.46 seconds. Workspace descendants in the test client rose from 4,515 to 6,326. This is a short desktop sample, not a sustained multiplayer benchmark. All new parts were anchored with collision, touch and query disabled. One visual folder survived respawn. Fresh Play sessions generated one folder each.

The same fixed Star Cap simulation matched at 2.34, 2.50, 3.22, 4.50, 7.64 and 9.20 seconds for hat position, camera position and field of view. Invalid target requests awarded nothing. Duplicate requests produced one catch and one placement per target. The first placed chick earned $3/s. Wood training reached Range 9 in five hits. Both two-catch tests ended at $9/s. The second reward is randomized. The invalid target test exercises rejection, not a separate physical miss mechanic.

Verified six plot and ring locations, both stall signs, four live HUD menu open/close interactions and Play mode asset loading. Tested simulated iPhone 13 landscape at quality 21 and portrait at quality 1, then restored automatic quality. The final range badge replaces a missing glyph. Physical touchscreen input, every plot owner's transactions, all stall purchases, sustained load and every possible moving target were not individually verified.

## Rollback

Disable HatVisualPass and restart Play, then save. All decoration and appearance edits are client-side and disappear on restart. Before-v2.rbxlx is the local pre-upgrade game build. The cloud change is separate from the original local build system. Replacing the cloud place with that local build would remove the upgrade.
