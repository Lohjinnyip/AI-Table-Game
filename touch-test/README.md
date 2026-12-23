# Round table touch test

A tiny Godot 4 app to run on the real table **before** we build the game. It shows:

- the visible circle (the dark red corners should be hidden on a round screen);
- every touch as a coloured ring with its number and how long it has been held. A touch that hasn't moved
  for 5 s turns grey and says "still": that's what a cup or an elbow looks like;
- touches now, the most touches at once, and the total;
- frame rate and the worst frame in the last 3 s;
- device info: model, Android version, screen size, GPU, CPU cores, RAM;
- a **Load** button in the centre: tap it to draw 0 / 300 / 1500 moving dots and see whether the frame rate holds.

## Run it on this PC

1. Download **Godot 4** (latest stable, the *standard* build, not .NET) from https://godotengine.org/download/windows/.
   Unzip it. There is nothing to install.
2. Open Godot, click **Import**, and choose `touch-test/project.godot`.
3. Press **F5**. The mouse acts as one touch.

## Put it on the table (Android)

You need these once:
1. In Godot: **Editor → Manage Export Templates → Download and Install**.
2. Install **OpenJDK 17** and the **Android SDK** (Android Studio is the easy way to get the SDK).
   Then in **Editor → Editor Settings → Export → Android**, set the Java SDK path and the Android SDK path.
   (Godot's guide: *Exporting for Android* in the Godot docs.)

Then each time:
3. **Project → Export → Add… → Android**. Turn on **Screen → Immersive mode**. Use the debug keystore Godot made.
4. **Export Project** to make an APK, e.g. `touch-test.apk`.
5. Copy the APK to the table on a USB stick and open it there. You may need to allow *install from unknown sources*.
   Or connect by USB with debugging on and run `adb install touch-test.apk`.

## What to report back

- The device info lines (take a photo of the screen).
- **Most at once:** put down as many fingers as you can, with 2–4 people. Does it reach 8? 10? More?
- Frame rate at **0, 300 and 1500** dots, and the worst frame number.
- Are the red corners hidden? Is the white circle fully visible, or is its edge cut off?
- Put a cup and a bag on the glass. Do they make touches? Do those touches get stuck after you lift them?
- Drag two fingers past each other. Do the numbers swap, or does a ring jump?
