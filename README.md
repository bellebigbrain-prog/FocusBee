# FocusBee 🐝

**An educational visual-attention game for primary-school children.**
Diploma in Multimedia final-year project by **Belle**.

FocusBee helps children practise visual attention through six short, playful mini-games: looking closely, searching, matching, tracing paths, comparing and remembering. Every illustration, including the FocusBee mascot, is Belle's original artwork.

**▶ Play the web version:** https://app.focusbee.workers.dev/

<p align="center">
  <img src="docs/screenshots/start.png" width="200" alt="Start screen">
  <img src="docs/screenshots/bs_play.png" width="200" alt="Bee-Spotter">
  <img src="docs/screenshots/nt_mid.png" width="200" alt="Nectar Trail">
  <img src="docs/screenshots/qp_check.png" width="200" alt="Queen's Pattern">
</p>

---

## The six mini-games

| Mode | Game | Skill | How it plays |
|---|---|---|---|
| Easy | **Find the Target** | Object Discrimination | Find the named object among six; later rounds add look-alikes of the same colour or kind |
| Easy | **Bee-Spotter** | Visual Search | Find 5 bees peeking out from behind the scenery in a garden scene |
| Medium | **Match the Shape** | Shape Recognition | Pick the option with the same shape *and* colour as the example |
| Medium | **Nectar Trail** | Path Tracing | Tap or drag along the honeycomb trail to lead FocusBee to the flower, avoiding dead ends |
| Hard | **Spot the Difference** | Visual Comparison | Find 5 differences between two pictures |
| Hard | **Queen's Pattern** | Pattern Memory | Watch a sequence of coloured honeycomb tiles, then repeat it in the same order |

Finishing both games in a mode unlocks the next mode (Easy → Medium → Hard).

<p align="center">
  <img src="docs/screenshots/ms_play.png" width="200" alt="Match the Shape">
  <img src="docs/screenshots/sd_found.png" width="200" alt="Spot the Difference">
  <img src="docs/screenshots/ftt_result.png" width="200" alt="Result screen">
  <img src="docs/screenshots/journey.png" width="200" alt="Your Journey">
</p>

## Scoring

- **20 points** for each answer that is right on the first try. After a Try Again, that round scores 0.
- **Stars:** 3 stars for 90% or more, 2 stars for 60–89%, and 1 star for anything lower. Finishing a game always earns at least 1 star.
- **Timer:** counts up so children can see their time. There is no time limit.
- **Mistakes:** a wrong answer shows a friendly "Try Again!" and the child tries the same round again. There is never a game over.

## The 33 interfaces

- **8 main screens:** Start, How to Play, Select Mode, Game Selection, Game Instruction, Gameplay, Result and Your Journey.
- **18 game screens:** an Instruction, Gameplay and Result screen for each of the 6 games.
- **7 supporting interfaces:** Correct Feedback, Try Again, Pause Menu, Level Completion, Progress Map, Settings and Exit Confirmation.

## Repository layout

```
ios/     Native iPhone and iPad app (Swift + SwiftUI, Xcode project)
web/     Web version for the exhibition (HTML, CSS, JavaScript; no build step)
booth/   Exhibition QR code and A4 booth poster
docs/    Screenshots used in this README
```

## iOS app (main project)

- **Built with:** Swift and SwiftUI. No third-party packages.
- **Requires:** iOS / iPadOS 17 or later, and **Xcode 16 or later** to open.
- **To run:**
  1. Open `ios/FocusBee.xcodeproj`.
  2. Pick an iPhone or iPad simulator.
  3. Press **Run** (⌘R).
- **Architecture:** shared `GameSession` (rounds, scoring, feedback, pause, timer), one engine and view per game, router-based navigation, and progress saved as JSON on the device.
- **Testing:** see [`ios/README.md`](ios/README.md) for the folder guide and a test checklist for every stage.

## Web version (exhibition)

- **What it is:** a static website with the same games, rules and artwork as the iOS app. It runs on any phone, tablet or laptop browser.
- **Running it locally:** serve the `web/` folder with any static server, for example `python3 -m http.server` inside `web/`.
- **Deploying:** upload the contents of `web/` to Cloudflare (Workers & Pages → drag and drop).
- **Exhibition mode:** a switch in Settings that opens all modes, so booth visitors can try any game straight away.

## Credits

- **Concept, mascot, illustrations and design:** Belle
- **Font:** [Baloo 2](https://fonts.google.com/specimen/Baloo+2) by Ek Type, used under the SIL Open Font License. The licence is included in the font folders.
- **Sounds:** simple original placeholder sounds made for this project.

## Copyright

© 2026 Belle. All rights reserved.
The FocusBee name, mascot and all artwork may not be reused without permission.
