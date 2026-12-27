STARSPIN!    /    HAT THROW FOR ANIMALS
10-second Roblox Studio animation study

What is here

Starspin.rbxmx         Importable LocalScript with the self-contained 3D scene
Starspin.client.lua    Identical source for manual setup or editing
Starspin.wav           Original music and effects mixed to the ten-second timeline

Play the shot

1. Unzip the kit. Open a test place in Roblox Studio and find StarterPlayer > StarterPlayerScripts in Explorer.
2. Insert Starspin.rbxmx from file under StarterPlayerScripts. Verify that the resulting child is a LocalScript named Starspin. If file import is unavailable, create a LocalScript there named Starspin and replace its contents with the full text of Starspin.client.lua. Use just one copy.
3. Press Play with a player character. The scene starts automatically. Replay repeats the shot. Close removes the preview until the next Play session. It only runs in Studio.
4. For sound, import Starspin.wav as audio under the account or group that owns the experience, allow the experience to use the audio and wait for it to be available. In the LocalScript change the numeric AUDIO_ID on line 4 from 0 to your audio asset ID. Leave off the rbxassetid prefix. Restart Play. A zero ID intentionally plays the animation silently.
5. If the audio loads slowly, try Replay. If it stays silent, check the asset permission, the experience audio volume and Studio Output. Starspin.mp4 has the finished mix embedded for immediate viewing.

The preview

A local ViewportFrame contains the demo avatar, stitched cap, field and Sun Chick. The scripted shot begins after a ×6 luck roll. It shows a fixed Huge Gold catch worth +$24/s. There are no real rewards, remotes, purchases or save operations. Close the scene before testing normal movement. The viewport covers the game visually, and the underlying place can continue running.

The MP4 and the Lua scene share the same 3D coordinates, poses and camera timing. The MP4 uses a separate renderer for rounded edges, shadows, bloom, grass studs, streaks, type and other finishing effects. The Studio version uses native parts and GUI text. Lighting, proportions, text and frame rate can differ. The camera within the viewport leaves the place camera alone.

Edit the shot

Look for cap, avatar, chick and field to change models. Edit flight and orbit to change the brim path. The function frame controls the camera and timed animation. The section headed STUDIO PLAYER handles visible parts, captions, sound and playback. This standalone preview favors editable shapes over a small instance count. For live play, adapt the motion to your actual rigs and server result using the separate master prompt. Keep the preview script out of the released experience.

Cue points in seconds

0.00   Grip the brim
0.76   Lift and wind up
2.34   Release and air ring
2.51   Chase camera
3.56   Begin orbit
4.34   Big
5.18   Large
6.02   Huge
6.32   Rise over the head
7.64   Crown, gold finish and confetti
8.35   Income appears
10.00  Hold final pose for Replay or Close

Verification

The video was rendered at 1280 × 720, 30 fps. The script passed a Lua syntax check and a simulated playback, replay and cleanup test. The model and audio have not been tested in Roblox Studio. Use an isolated test place for the first run.
