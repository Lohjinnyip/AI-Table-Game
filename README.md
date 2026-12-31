# New game: learn what AI is, on a round multi-touch table

> **For Claude (and anyone new to this repo):** read this file first. It explains what we are building,
> who it is for, the hardware it runs on, how we like to work, and our last project, AIG, which you can
> use as a reference. Parts marked **Open** are not decided yet. Ask the user about them instead of guessing.
> **Making something new?** Follow the checklist in section 10.

---

## 1. The game in one paragraph

A light 2D (or 2.5D) puzzle game for children aged 5–12. The real goal is to teach **what AI is and how
it learns**. Kids play short levels of logic puzzles, and each level shows one AI idea through play:
learning from examples, spotting patterns, mistakes caused by bad examples, learning by trying, and so on.
It runs on a **PETRONAS interactive round multi-touch table (Android)**, so 1, 2 or 4 children can play at
once, standing around the table.

The first screen asks what to learn: **AI** (the 15 AI worlds) or **Jawi** (3 Jawi play spaces from the user's
"Misi Jawi Terengganu": match letters, put word tags on market stalls, build words from parts). Both sides use the
same round menu.

---

## 2. Who plays

| Age | What they can do | What that means for the game |
|---|---|---|
| 5–7 | Can't read well yet, short attention span, big taps and drags | Every puzzle works without reading. Pictures, voice, animation. Levels of 1–3 minutes. |
| 8–12 | Reads, enjoys logic and challenge, likes to "beat" things | Harder puzzles and optional short text. A bit more "why it works". |

- Players are usually strangers walking up to the table at an event or exhibition, often with a parent nearby.
  The game must **explain itself in 5 seconds**, with no sign-in. Every level starts with a short **"How to play"**
  demo (the user, 28 Dec 2026, after a beta test where an adult didn't understand the games): a ghost hand really
  plays one move while touches wait, about 5–8 s, then the kids play. Nobody can skip it, so keep it short.
- Children leave mid-game. A level must be safe to abandon, and the game must reset itself when nobody touches it
  (attract mode after about 60 s idle).

---

## 3. The main reference: Pok Pok (https://playpokpok.com/)

We take the **feel** of Pok Pok, not its content.

**Take:**
- Calm, cosy, playful. No timers, no stress, no "game over" screens, no losing lives.
- Hand-made, warm, soft illustration. Gentle colours.
- Everything responds when touched: wobble, squish, sound. Curiosity is rewarded.
- Little or no text. Children learn by poking.
- No ads, no purchases, no dark patterns.

**Don't take:** their characters, art, sounds, names, or any specific toy or screen. All art and characters must be our own.

**Where we differ from Pok Pok:** Pok Pok is mostly open-ended play without levels. Our game **has levels and puzzles
with a goal**. Keep Pok Pok's no-stress feel: a wrong answer is a funny reaction and a hint, never a fail screen.

**Decided (23 Dec 2026): art style A, soft crayon.** Flat, friendly shapes with crayon texture and a light paper
grain, and no outlines (see below). Palette: cream #FFF4E2, peach #F6B48F, sky #9CC9E8, leaf #8CC084, sun #F7D46B, ink #4A3B33. The four options we
compared are in `docs/art-styles/index.html`.

**Decided (23 Dec 2026): one theme per world.** Each world has its own setting, and each level in it looks different
(a new cloth, belt or decoration), so the game never looks repetitive. Everything keeps the same soft crayon look.
These stay the same in every level, so kids never relearn anything: the pebble bot, green = yes and pink = no, the
card style, the home button and how dragging works. World 2 (training data) is a **fruit stall**: level 1 morning
stall (wooden belt, peach gingham), level 2 market day (blue awning belt, sky gingham, bunting), level 3 evening
market (peach awning belt, yellow gingham, party lights that never twinkle). World 4 (missing examples) is a garden.
The other worlds' themes are chosen when each world is built, each one different from the rest. **Play pieces per game (decided 23 Dec 2026):**
each game has its own set of things instead of all using fruit, drawn in `game/scripts/things.gd` (`Things.GAME_SET`
lists which game uses which set; Items passes those kinds on, so cards draw them unchanged).

**Who draws:** Claude draws all the art; the user does not draw. How it works:
1. Claude draws each piece as a clean SVG in code (flat shapes and outlines).
2. A script bakes each SVG to a PNG with the crayon look: wobbly lines and paper speckles, see-through background.
   It uses headless Edge, because Godot's SVG importer does not support SVG filters.
3. In the game, a full-screen crayon shader (`game/shaders/crayon.gdshader`) adds the crayon texture and paper grain
   to everything. **No outlines (decided 23 Dec 2026):** on a laptop window (~750 px) the outlines made the text smudgy
   and the small fruit hard to see, so the user picked "no outlines, just the crayon texture" (shader `outlines` = 0;
   the outline code is kept, switched off). The notes below are from when outlines were on: **outlines were medium** (3 px on a 1080 px table) and sit just outside each shape, so small
   things stay easy to recognise. Lines eating into shapes made objects hard to see; 1.8 px was too thin. **The lines shimmer only slightly** (about 3 small changes a second): 8 a second was too jittery and
   hurt to look at, and fully still lines felt too still. **The "more crayon" look was picked:** waxy diagonal
   streaks in the colour, grainy and slightly broken lines, each outline a darker shade of its object's colour, and
   straight lines with a fine rough edge instead of long bumps. The crayon texture gently redraws about every 2 s (1.5 s felt a little quick).
   To look at all the items in one place: `godot --path game --script res://tools/item_gallery.gd`. Taps squish and wiggle with Tween; keep all motion slow and
   gentle, never flickering.

---

## 4. What the children should learn (AI ideas, kid-sized)

Each idea becomes one world or a set of levels.

**Decided (23 Dec 2026):** the first version has the **core 5** worlds: #1 rules vs learning, #2 training data,
#3 patterns/features, #4 bad or missing examples, #5 testing and fixing. **The first world we build is #2, training data.**
Ideas 6–10 can come later.

| # | AI idea | Kid version | Puzzle idea |
|---|---|---|---|
| 1 | Rules vs learning | "Some machines follow rules. AI learns from examples." | Program a robot with arrows (rules), then teach a second robot by showing it examples, and compare. |
| 2 | Training data | "AI learns from the examples we show it." | Sort pictures into two baskets (apples / not apples) to train the robot, then watch it sort new ones. |
| 3 | Patterns / features | "AI looks for clues." | Choose which clues (ears, colour, shape) help the robot tell cats from dogs. |
| 4 | Bad or missing examples (bias) | "If the robot only saw red apples, it thinks green apples aren't apples." | The robot makes a funny mistake, and kids find and add the missing examples. |
| 5 | Testing and fixing | "We check AI and help it improve." | Test the robot, count its mistakes, retrain, and watch the score go up. |
| 6 | Prediction | "AI guesses what comes next from what it has seen." | Sequence and pattern puzzles: what comes next? |
| 7 | Learning by trying (reward) | "The robot tries, gets a treat when it does well, and tries again." | The robot learns a maze over several tries, and kids place the rewards. |
| 8 | Yes/no questions (decision trees) | "AI can ask questions to decide." | Build a question path that sorts animals. |
| 9 | Teamwork inside AI (neural networks, ages 9–12) | "Many tiny helpers each vote." | Connect light-up nodes so the right answer lights up. |
| 10 | AI can be wrong; people are in charge | "AI makes things from what it has seen. It can make mistakes, so always check." | Spot what the AI-made picture got wrong. Kids decide what is OK to share. |

**Rules for the teaching:**
- AI is **not magic and not alive**. The game should show it as a tool that learns from examples people give it.
- Show the idea through play first, and say it in one short sentence afterwards, read aloud by voice.
- No scary AI and no "robots take over" themes.

---

## 5. The hardware: PETRONAS interactive round table

A round touch screen built into a table top, about waist-high, running **Android**. People stand all around it,
and they put things on it (drinks, bags, hands).

**This changes the design:**
- **There is no "up".** Players stand on every side, so each player's buttons, text and prompts face *their* edge.
  Shared things sit in the centre and should read from any side: pictures, not words, or slowly turning.
- **The screen is a circle.** The display is probably a rectangle with a round mask, so nothing important can go in
  the corners. Lay things out in rings and slices, not rows and columns.
- **Many touches at once, from different people.** Every touch must belong to the right player and must not cancel
  another player's drag.
- **Things placed on the table.** Cups and elbows cause stray or stuck touches. Ignore touches that stay still for
  a long time or are very large, and never let one stuck touch block the game.
- **Very light.** Assume a modest Android box. Target a steady 60 fps (at least 30) at the table's resolution,
  small textures, a small download, no heavy 3D, no 3D physics.
- **Offline.** Assume no internet at the venue. Everything is bundled in the app.
- **Kiosk mode.** The app starts on boot, stays full screen, and staff can't leave it by accident (a hidden
  staff gesture opens settings).
- **Sound:** a noisy hall, so sound is a bonus. Every instruction must also work without sound.

**What we know from a photo of the real unit (Dec 2026):**
- It is a **truly round screen**: a dark round glass panel in a wide silver/white ring frame, about 60–75 cm across (a guess from the
  desk it sits on). It is a separate top unit that sits on a stand or table base.
- Round screens usually still report a **square** resolution to Android (for example 1080 × 1080). The corners exist in software
  but can't be seen, so nothing may sit outside the circle.
- The model name is not known yet. An image search matched it to a telescope solar filter, which only looks similar. That is not this device.

**How to find the exact specs (on the device itself):**
1. A label or sticker on the underside or back of the unit, or in its paperwork: brand and model.
2. Android **Settings → About**: model, Android version, RAM, storage.
3. A free spec app (for example *Device Info HW* or *AIDA64*): CPU, GPU, screen resolution and density.
4. A free *multi-touch test* app: put many fingers down and count how many touches it tracks.
5. Ask PETRONAS or the supplier for the spec sheet.

**Decided (23 Dec 2026):**
- It is a **special-order round Android table**. **Read from the device (24 Dec 2026):** Rockchip RK3566 (model YF_028E),
  4 cores at 2.0 GHz, Mali-G52 GPU, **8 GB RAM** (not 3 GB as first thought), Android 11, a **1280 × 1280** screen at 57 Hz,
  ILITEK touch with **20 touches**. The GPU is modest: the game first ran at only ~8 fps there (see docs/DEVELOPMENT.md).
- **Drawing rule (24 Dec 2026, from measuring on the table):** don't rebuild still scenery in `_draw` every frame.
  Hundreds of draw calls or thousands of shapes per frame are too slow there. Draw still parts once with `Baked`
  (`scripts/baked.gd`); a part that only moves or turns as one piece can be baked too, and the node moved or turned.
  A small moving picture (a card face, a cart, a robot's body, an item) is a **stamp** (`scripts/stamp.gd`): drawn once
  into a texture, then shown with one draw call wherever it goes (`Stamp.draw`, `BeltLevel.stamp()`, `Items.stamp`).
  A card redraws only when its `_look()` changes. Redraw live only what really changes each frame.
  **No stutter during play (the user, 25 Dec 2026: a hitch is fine while loading or changing stage, never in play):**
  don't put anything that changes during play into `_scenery_key()` (redrawing the whole scenery is a slow frame);
  and keep stamp keys to what really changes the picture. A new stamp costs a frame's spare time, so split a picture
  whose part changes often (a card is a shared blank with its lift-step shadow plus a face that ignores lift).
  What changes during play is drawn live and cheaply instead (stamps; one `draw_multiline` per colour, cached until
  it changes). Pictures needed now and then in play (each lift step) are made when the level opens and kept
  (`Stamp.keep`; see `Card._make_blanks`). A picture each new thing will need later (a card's lifted face: every card
  has its own random colour) is made early on a quiet frame with `Stamp.warm` (see `Card._draw`). Costly game
  logic asked again and again (the robot's guesses) is cached until what it depends on changes. How to check (log
  scenery redraws; count slow frames on the table while a probe plays along): docs/DEVELOPMENT.md, "no stutter
  during play".
  The GPU is the other limit: every pixel drawn costs, even a see-through one. Show a big see-through picture only where
  it has something (`Baked.ring`, `Stamp.draw_parts`). Keep per-pixel shader maths light. Each world now runs at
  56–57 fps on the table (see docs/DEVELOPMENT.md, "speed on the real table, part 2").
- It will be used in a **permanent museum**: running all day, every day, with staff nearby. Kiosk mode, attract mode and
  auto-reset are must-haves.

**Still open, ask the user:**
- The exact table: model, screen size, resolution.
- Android version, CPU, GPU, RAM.
- How many touch points does it support? (4 players × 2 hands = 8 or more needed)
- Can it recognise objects placed on it (tangible markers)? The photo shows cups on the table.

---

## 6. Players: 1, 2 or 4

- **Joining:** each player taps their own "seat" spot at the table's edge to join. Seats can be anywhere around the circle.
  Up to 4 players; the layout adapts to however many joined.
- **1 player:** the whole table is theirs, and the puzzle faces their seat.
- **2 players:** usually opposite each other. Puzzles mostly **co-op**: both help train the same robot, one from each side.
- **4 players:** each has a quarter (slice) near them, plus the shared centre. For example, each player sorts their own
  pile of examples, and the shared robot in the middle learns from all of them.
- **Prefer co-operation to competition.** Players may be strangers and ages 5 and 12 together. Gentle "race"
  modes are OK as extras, but the younger child should never lose badly.

---

## 7. Technology

**Decided (23 Dec 2026): Godot 4, 2D, GDScript.** The options we weighed are kept below for reference.

**Needs:**
- Android
- 2D, lightweight, strong multi-touch
- Works offline
- Easy to tweak art and levels

| Option | Good | Watch out |
|---|---|---|
| **Godot 4** (2D) | Free, small and fast Android builds, good multi-touch, built-in tools for 2D animation and levels | A new tool for the team (GDScript) |
| **PixiJS or Phaser + TypeScript, packaged with Capacitor** | Same language and tools as AIG (TypeScript, Vite, Capacitor) | Runs inside Android's WebView, which may be slow on a weak box. Test on the real table early. |
| Unity | Powerful | Heavy for this. Not recommended. |

**Whichever we pick:** build a tiny test app first that draws a circle, tracks 10 touches and shows the frame rate,
and run it on the real table before building the game.

**Building for the table (27 Dec 2026):** export the Android preset as a **release** build ("Export With Debug" off;
or `godot --headless --path game --export-release Android ../builds/ai-table-game.apk`). It is signed with the key in
`%APPDATA%\Godot\keystores\ai-table-game-release.keystore` (password in the .txt beside it; never in the repo; back
it up). Install by uninstalling the old copy first, then installing the new APK (the user's standing request), and
check the home-screen icon is still there. Measure speed on the table, not the PC: script time there is ~12× the PC's.

---

## 8. Our last project: AIG (use it as a reference)

**AIG (AIGenius / "AIpreneur")** is a game and learning platform for children (mostly 5–8) in Malaysia.
Kids run their own shop in a walkable 3D town, make products with drawing and AI tools, hire helpers and robots,
and learn business and AI ideas through lessons, a guide robot and Levels 1–4. Around the game there are:
- portals for parents, teachers, admins and a front desk;
- a physical venue (Jungle Gym) with classes, a printed passport and a Level Pass.

- **Location on this computer:** `C:\Jinyip\Visual Studio\AIG\aigenius-full`
- **Tech:**
  - Frontend: React 18 + TypeScript + Vite, 3D with three.js / react-three-fiber, Capacitor for mobile.
  - Backend: Laravel 12 + MySQL + Redis in Docker.
- **Useful places to look:**
  - `frontend/src/components/city/`: the game, including the guide robot (`GuideBot.tsx`, `RobotTip.tsx`, `ShopRobots.tsx`).
  - `frontend/src/lib/`: game logic.
  - `frontend/src/i18n/locales/{en,ms,zh}/`: translations, English, Malay and Chinese.
  - `frontend/scripts/check*.cjs`: hundreds of small automated checks, one per feature.
  - `docs/AIPRENEUR-DEVELOPMENT.md`: the development log. It is over 1 MB, so **search it**, don't read it whole.

**What to reuse from AIG:** the ideas and the teaching style, not the code. AIG is a heavy 3D web app, and this game
must be light 2D on Android. Specifically:
- how AIG explains AI to kids (lessons, robot tips, the guide robot's short spoken lines);
- its three languages;
- its kid-UI rules (below).
- **Decided (23 Dec 2026): this game gets its own new mascot**, not AIG's robot. Its look is still to be designed:
  offer style options and let the user pick. **Decided (23 Dec 2026): the pebble bot**: a round peach robot with a
  dark screen face (cream eyes and smile), a yellow bulb antenna, stubby arms and feet, and a small sky-blue light on its
  belly. Drawing: `docs/mascot-options/src/pebble.svg`; the other options are in `docs/mascot-options/index.html`.

---

## 9. How the user likes to work (carried over from AIG)

- **Give a progress percentage (0–100%)** in every update.
- **Ask before any UI or visual design choice.** Offer options and let the user pick.
- **Normal-case text, never ALL CAPS**, in the game and in buttons.
- **Kids never scroll.** Every screen and panel fits at once. Cut words rather than add more.
- **Languages:** English, Malay, Chinese and Jawi, with the same keys in each file. Kids who can't read get voice and
  pictures. In Malay, "you" is always *kamu* (not *anda*). Chinese is simplified. The table starts in Malay (it goes to
  Terengganu). Jawi is the Malay written in Jawi script: every Malay line needs a row in `game/lang/jawi.tsv` (DBP
  spelling; `tests/check_language.gd` fails if one is missing). Picking a line goes through `Lang.pick`
  (`scripts/lang.gd`). `docs/TRANSLATION-CHECK.md` lists every line for a native speaker to check.
- **Run only the checks for what you changed.** The user runs the full test suite at the end.
- **Commit or push only when the user asks.**
- Keep a short development log, e.g. `docs/DEVELOPMENT.md`: date, what was asked, what changed, what's still open.
- Keep personal details (emails, names) out of anything sent to outside services.

---

## 10. Making something new: checklist

For a new world, level or feature (28 Dec 2026). Work through it in order.

**Before building**

1. **Read first:** this README, `game/README.md` (which file does what) and the top of `docs/DEVELOPMENT.md`. Other
   chats may be editing the same files: say which world you are working on, and re-read a file just before you
   change it.
2. **Agree the idea with the user:** what kids do, which AI idea it teaches (section 4), and how it works for 1, 2
   and 4 players (section 6). Vary the kind of play; not every level should be card sorting.
3. **Ask before any look or design choice:** offer a few options, and let the user pick.
4. **Make a save point** (ask the user first) before a big change, so it can be undone.

**Building**

5. **The pieces of a world:** a scene (`game/world_xxx.tscn`); a script in `game/scripts/`, usually built on
   `PlayLevel` (`play_level.gd`), which gives levels, the top stage, the robot, cards and touches; and an entry in
   `Menu.WORLDS` with a title in all three languages in `TEXT` (`scripts/menu.gd`). Try it on the PC with F5 (the
   mouse is one touch).
6. **"How to play":** level 1 is a guided round. The ghost hand shows each step of one round (`_tutorial_move()`
   gives the next step from the game's state, including taps on bells and levers), and a kid does it. Say when the
   level has taught every kind of step in `_guide_taught()`, usually after the robot's first turn. Until then the
   hand shows each step at once; after it, only after 10 s. Teach how a step is done, not the answer to the puzzle.
   Also give `_demo_level()` and `_hand_ready()`. Add the game to `tests/check_guide.gd` and `tests/check_tutorial.gd`.
7. **Round table, any seat:** it must work with 1, 2, 3 or 4 players sitting anywhere round the circle, and face each
   player. Prefer playing together to racing.
8. **Kids:** no scrolling (everything fits at once); few words, in normal case, never ALL CAPS; English, Malay
   ("kamu", never "anda"), simplified Chinese and Jawi (a row in `game/lang/jawi.tsv` for each new Malay line), with
   new lines added to `docs/TRANSLATION-CHECK.md`; no fast or
   jittery motion (a slight shimmer at most); it goes back to the menu by itself after 10 minutes with no touches.
9. **Smooth on the table** (section 5, "Drawing rule" and "No stutter during play"). A hitch is fine while a level
   opens or the stage changes, never during play:
   - Draw scenery that doesn't move once (`Baked`), and only what really changes each frame live.
   - Leave anything that changes during play out of `_scenery_key()`: redrawing the scenery is a 9–52 ms hitch.
   - Draw small moving pictures as stamps (`Stamp.draw`). Put in a stamp's key only what changes the picture, never
     time or position. Make pictures needed during play when the level opens (`Stamp.keep`), or on a quiet frame
     (`Stamp.warm`).
   - Avoid big see-through layers (every pixel costs the GPU, even an invisible one) and hundreds of shapes a frame.
   - Remember the answer to costly game logic until what it depends on changes.
10. **Keep the `game` folder clean:** everything in it goes into the app, except `tests/` and `tools/`. Put
   screenshots and scratch files elsewhere.

**Checking**

11. **Write a check** in `game/tests/check_<world>.gd` (and `_players`, `_random` ones like the other worlds) and
    run it headless (`game/README.md`, "Checks"). Run the checks for what you changed; the user runs them all at
    the end.
12. **Test on the real table,** not just the PC: the PC is about 12× faster, so smooth on the PC proves nothing.
    Build and install: `game\tools\install_on_table.ps1` (it uninstalls the old copy first, as the user wants).
    Measure smoothness: `game\tools\speed_check.ps1 -Worlds <id> -Players 1,2,3,4` (and `-Level 2`, `3` ...). Each
    case should say "ok": 56.5 fps or more while a card is held, idle and during the "How to play" demo, and at
    most 3 slow frames. For a slow frame, the full log says whether new
    pictures were made, or whether the game's code took long (high `script_ms`) or the GPU did (low `script_ms`).
13. **Look at it:** take screenshots for 1 and 4 players and check them (compare with the old ones when changing a
    look).

**After**

14. **Write it down:** a new entry at the top of `docs/DEVELOPMENT.md` with what was asked (the user's words), what
    changed, how it was checked and what is still open. Update `game/README.md` for new files.
15. **Commit only when the user asks** (on a branch, never pushed without asking). Give a 0–100% progress figure in
    every reply.

## 11. First steps for Claude in this repo

1. Ask the user the **Open** questions in sections 5, 7 and 8 (table model and specs, engine choice, mascot).
2. Once the engine is chosen, make the tiny touch test (circle + 10 touches + frame rate) and have the user run it
   on the real table.
3. Agree the list of AI ideas and the first world (section 4) with the user.
4. Prototype **one** level end to end, for 1 and 2 players, with placeholder art, and test it on the table.
5. Then the art style (ask first), 4-player layout, attract mode, languages and kiosk mode.
