# FocusBee: Stage 6 (all 33 interfaces built)

## Open and run
1. Double-click `FocusBee.xcodeproj` in this folder (needs **Xcode 16 or later**).
2. Choose an iPhone or iPad simulator at the top of Xcode and press **Run** (⌘R).
3. The app opens on the **Start screen**. PLAY → How to Play (first time only) → Select Mode → Game Selection → Game Instruction → START.
4. **Developer menu** (Debug builds only): tap the faint wrench in the top-right of the Start screen. From there you can open the Design System Gallery, open Your Journey, mark modes as completed to test unlocking, and reset progress.
5. To run on a real device: select the FocusBee target → Signing & Capabilities → choose your Team.

Minimum iOS/iPadOS: 17.0. No third-party packages.

## Stage 5a: what to test (Find the Target)
| Check | Expected |
|---|---|
| Easy → Find the Target → START | 10 rounds. Prompt like "Find the yellow star!" over 6 of Belle's objects |
| Tap the right object | Tile turns green, Correct! overlay, +20 pts, next round after about 1 second |
| Tap a wrong object | Tile turns pink and wiggles, Try Again! overlay; same board again; that round then scores 0 |
| Later rounds | More look-alikes (e.g. yellow star with yellow square and yellow hexagon) |
| Pause button | Timer stops. Resume / Restart / How to Play (LET'S GO! comes back) / Exit → Exit Game? (No / Yes) |
| Switch away from the app mid-game | Game pauses itself |
| Finish | Result: stars (3 = 9–10 correct, 2 = 6–8, 1 = fewer), correct answers, time, score; Replay makes new rounds |
| Next Game | Opens Bee-Spotter's instruction |
| Developer menu → Mark Easy completed, then finish Find the Target | Next leads to "Easy Completed!" → Continue → Your Journey |
| Game Selection after playing | Card shows the best stars |

## Stage 5b: what to test (Bee-Spotter)
| Check | Expected |
|---|---|
| Easy → Bee-Spotter → START | One of two gardens (Flower Meadow or Lily Pond) with 5 bees peeking out from behind scenery |
| Tap a bee | Correct!, +20 pts; the bee pops out with a gold ring and tick; counter goes 1/5, 2/5 … |
| Tap the scene where there's no bee | Try Again!; the next bee found then scores 0 |
| Replay | New garden and new hiding spots (5 of 9 per garden, chosen at random) |
| Finish both Easy games | Next → "Easy Completed!" → Continue → Your Journey, with Medium unlocked |

## Stage 5c: what to test (Match the Shape)
| Check | Expected |
|---|---|
| Medium → Match the Shape → START (Developer menu → Mark Easy completed, or finish both Easy games) | 10 rounds: an example shape in a blue card, three options below |
| Rounds 1–3 | Other options differ in both shape and colour |
| Rounds 4–7 | One option is the same shape in another colour |
| Rounds 8–10 | Same shape/other colour AND other shape/same colour; only the exact match is right |
| Right / wrong | Same Correct / Try Again rules as the other games |

## Stage 5d: what to test (Nectar Trail)
| Check | Expected |
|---|---|
| Medium → Nectar Trail → START | 10 honeycomb boards: bee on the bottom tile, flower near the top, gold trail tiles |
| Tap the next gold tile on the way to the flower | Bee hops there; tiles behind it turn green |
| Drag a finger along the trail | Works the same as tapping tile by tile |
| Step onto a dead-end branch next to the bee | Tile turns pink, Try Again!; the bee stays where it was |
| Tap a far-away tile or an empty cell | Bee just wiggles; no penalty |
| Reach the flower | Correct!, +20 pts (0 if there was a Try Again on this board), next board |
| Later boards | Longer trail and more dead ends (1 → 2 → 3 branches) |
| Finish both Medium games | "Medium Completed!", Hard unlocked |

## Stage 5e: what to test (Spot the Difference)
| Check | Expected |
|---|---|
| Hard → Spot the Difference → START (Developer menu → Mark Medium completed) | Two pictures side by side (Bee's Garden or Lily Pond Picnic); 5 differences |
| Tap a difference in either picture | Correct!, +20 pts, an amber circle appears in BOTH pictures, counter 1/5 … |
| Tap somewhere that isn't different | Try Again!; the next difference found then scores 0 |
| Tap a difference already circled | Nothing happens |
| Replay | New picture pair and a new set of 5 differences (from 9 per pair) |
| The bee | Never changes; differences are only in the scenery |

## Stage 6: what to test (supporting interfaces and sound)
| Check | Expected |
|---|---|
| Start → gear (top-right) | Settings: Sound Effects, Background Music, How to Play, Your Journey, About FocusBee |
| Background Music switch | Soft looping tune stops / starts at once; remembered after relaunch |
| Sound Effects switch | Correct / Try Again / tap / result / level-complete sounds on or off |
| Settings → Your Journey | Progress Map with a back button (returns to Settings) |
| Settings → About FocusBee | What FocusBee is, the six skills, credits, Reset progress (asks "Reset progress?" first) |
| Leave the app | Music pauses; it resumes when you come back |
| Device silent switch on | No sound (the app respects it) |

The sounds in `Assets/Sounds` are simple original placeholders made for FocusBee. To replace one, drop in a file with the same name (see `Sounds-README.txt`).

## Stage 5f: what to test (Queen's Pattern)
| Check | Expected |
|---|---|
| Hard → Queen's Pattern → START | "Watch the pattern!": coloured honeycomb tiles appear one by one (0.8 s each), then the whole row stays for 2 s |
| Then | The pattern hides (cream tiles with "?"), the palette lights up: "Repeat the pattern!" |
| Tap colours | They fill the dashed slots in order; the undo button removes the last one |
| Last slot filled | Each slot gets a tick or a cross; then Correct! or Try Again! |
| After Try Again | The same pattern is shown again; that round scores 0 |
| Rounds | 5 rounds with 3, 3, 4, 4, 5 tiles; the same colour never appears twice in a row |
| Pause while the pattern is showing | The pattern waits until you resume |
| Finish both Hard games | "Hard Completed!" → "You beat all 6 games!" |

## What's in the project
| Folder | Contents |
|---|---|
| App | `FocusBeeApp.swift`: entry point, registers the fonts |
| DesignSystem | `FBColor` (official palette), `FBFont` (Baloo 2 + SF Pro Rounded), `FBLayout` (8 pt spacing, radii, outline, sizes), `FBArt` (typed names for all 82 artwork assets) |
| SharedComponents | Honey button, round icon buttons, cards, Select Mode card, Game card, ribbon banner, outlined text, speech bubble, mascot view, bush footer, screen container, stars, round counter, progress bar, prompt pill, score/timer bar, answer tile, toggle, Correct / Try Again overlay |
| Navigation | `Route` (every screen), `Router` (push, back, home) |
| Progress | `PlayerProgress` (what's saved), `ProgressStore` (save/load JSON, unlock rules) |
| MainScreens | 01 Start, 02 How to Play, 03 Select Mode, 04 Game Selection, 05 Game Instruction (shared template), 08 Your Journey / S5 Progress Map, S4 Level Completion |
| GameLogic | `GameSession` (rounds, scoring, feedback, pause, timer), `ScoringRules` (20 pts, star bands), `Haptics` |
| Games/FindTheTarget | Round builder (object pool, look-alikes), game model, gameplay screen |
| Games/MatchTheShape | Shape/colour options, round builder, game model, gameplay screen. Colour versions of Belle's shapes are in Assets › GamePieces › MatchShapes |
| Games/NectarTrail | Honeycomb grid, trail builder (always exactly one route), game model, board view with tap and drag |
| Games/SpotTheDifference | Picture pairs built from Belle's art (`DifferencePictures.swift`), game model, picture view |
| Games/QueensPattern | Honeycomb colours, pattern model (watch → hide → repeat → check), gameplay screen |
| Games/BeeSpotter | Garden scenes built from Belle's scenery (`GardenScenes.swift`), game model, layered scene view |
| Games/Shared | `GameScaffold` (header, progress, score/timer, overlays), Pause Menu, Exit Confirmation, Result |
| GameModels | `Difficulty` and `GameID` (all six games: titles, skills, texts, art, rounds) |
| Settings | `SettingsStore` (saved switches), `AudioManager` (effects + looping music), Settings and About screens |
| Preview | `DesignGalleryView` and `DeveloperMenu` (testing tools) |
| Assets | `Assets.xcassets` (Mascot, MascotHeads, Scenery, UI, GamePieces, Brand, AppIcon) `Fonts/` (Baloo 2 + its OFL licence) and `Sounds/` (placeholder sounds) |



## About the artwork
Every image is Belle's original illustration, cut out of `Mascot_And_Elements_And_LOGONAME_For_Apps.pdf` with nothing redrawn. Each one is a transparent PNG rendered from the vector file at 600 dpi and capped at 1200 px. Images are always shown with `scaledToFit`, so nothing is stretched.

To replace any image later, drop a new PNG with the **same file name** into its `.imageset` folder.
