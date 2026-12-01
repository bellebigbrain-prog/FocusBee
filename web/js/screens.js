/* FocusBee web – main screens, matching the iOS app and Belle's blueprint. */
(function () {
  "use strict";
  const { h, icon, art, button, iconButton, header, ribbon, mascot, bubble, starRow, footer, confirmOverlay } = UI;
  const { Router, Progress, Settings, Sound, MODES, game, mode, gamesFor } = FB;

  const screen = (cls, ...kids) => h("main", { class: "screen " + (cls || "") }, ...kids);

  // 01 Start
  function start() {
    const play = () => {
      Sound.unlock();
      Router.push(Progress.data.hasSeenHowToPlay ? { name: "selectMode" } : { name: "howToPlay", arg: "first" });
    };
    return screen("no-footer",
      h("div", { style: { position: "absolute", right: "12px", top: "max(12px, env(safe-area-inset-top))" } },
        iconButton("gear", "Settings", () => Router.push({ name: "settings" }))),
      h("div", { style: { flex: "1 0 40px" } }),
      art("logo_focusbee", { alt: "FocusBee", style: { width: "min(300px, 78vw)" } }),
      h("div", { style: { height: "30px" } }),
      button("PLAY", play, "", { style: { width: "200px" }, "aria-label": "Play FocusBee" }),
      h("div", { style: { flex: "1 0 20px" } }),
      h("div", { style: { marginBottom: "calc(-1 * max(16px, env(safe-area-inset-bottom)) - 40px)" } }, mascot("bee_starEyes", Math.min(320, window.innerWidth * 0.8), true)));
  }

  // 02 How to Play
  function howToPlay(arg) {
    const tips = [
      ["Look Closely!", "Pay attention to every detail.", "var(--sky)", "var(--sky-edge)"],
      ["Spot & Match!", "Tap the right bee, shape or path.", "var(--honey)", "var(--amber)"],
      ["Beat All 6 Games!", "Unlock every challenge in the hive.", "var(--pink)", "var(--pink-edge)"],
    ];
    const go = () => {
      Progress.markHowToPlaySeen();
      if (arg === "first") Router.replace([{ name: "selectMode" }]); else Router.pop();
    };
    return screen("no-footer",
      h("h1", { class: "title", style: { marginTop: "24px" } }, "How to Play"),
      h("div", { style: { display: "flex", alignItems: "center", margin: "18px 0" } },
        bubble("Ready to train your eyes? Here's how!", "right"), mascot("bee_laughing", 96)),
      h("div", { class: "stack", style: { gap: "14px" } }, tips.map(([t, d, bg, edge]) =>
        h("div", { class: "card", style: { width: "100%", padding: "14px", textAlign: "center", background: bg, borderRadius: "20px",
          boxShadow: `0 4px 0 0 ${edge}, 0 4px 0 2.5px var(--brown)` } },
          h("div", { class: "heading" }, t), h("div", { class: "body" }, d)))),
      h("div", { style: { height: "22px" } }),
      button("LET'S GO!", go, "", { style: { width: "220px" } }));
  }

  // 03 Select Mode
  function selectMode() {
    const cur = Progress.currentMode;
    const hint = Progress.isCompleted("hard") ? "You beat all 6 games! Amazing!" :
      cur === "easy" ? "Finish both Easy games to unlock Medium!" :
      cur === "medium" ? "Finish both Medium games to unlock Hard!" : "You can play every mode now!";
    return screen("",
      header("Select Mode", "back", () => Router.pop()),
      h("div", { style: { position: "relative", width: "100%", height: "170px", display: "flex", justifyContent: "center", alignItems: "flex-end" } },
        art("bush_daisy", { style: { position: "absolute", left: "0", bottom: "0", height: "70px" } }),
        art("bush_whiteFlowers", { style: { position: "absolute", right: "0", bottom: "0", height: "70px" } }),
        h("div", { style: { position: "relative", marginBottom: "6px" } }, mascot("bee_laughing", 170, true))),
      h("div", { class: "stack", style: { gap: "14px", padding: "6px 8px" } }, MODES.map((m) => {
        const locked = !Progress.isUnlocked(m.id);
        const el = h("button", { class: "mode " + (locked ? "locked" : m.id), "aria-label": m.title + " mode" + (locked ? ", locked" : "") },
          art(m.icon), h("span", { class: "label" }, m.title),
          h("span", { class: "chev" }, locked ? icon("lock") : "›"));
        el.addEventListener("click", () => {
          Sound.unlock();
          if (locked) { el.classList.remove("wiggle"); void el.offsetWidth; el.classList.add("wiggle"); }
          else Router.push({ name: "gameSelection", arg: m.id });
        });
        return el;
      })),
      h("p", { class: "caption" }, hint),
      footer());
  }

  // 04 Game Selection
  function gameSelection(modeId) {
    const m = mode(modeId);
    return screen("",
      header(null, "back", () => Router.pop()),
      h("div", { style: { display: "flex", alignItems: "flex-end", gap: "6px", marginTop: "-28px" } },
        art("flower_pink", { style: { width: "38px" } }), ribbon(m.title + " Adventures", "yellow", 270), art("daisy", { style: { width: "38px" } })),
      h("div", { class: "stack", style: { gap: "16px", marginTop: "18px", padding: "0 6px" } }, gamesFor(modeId).map((g) => {
        const rec = Progress.record(g.id);
        return h("button", { class: "game-card", onclick: () => Router.push({ name: "instruction", arg: g.id }), "aria-label": g.title + ". " + g.card },
          art(g.icon),
          h("div", { class: "txt" }, h("div", { class: "heading" }, g.title), h("div", { class: "body", style: { fontSize: "15px", opacity: .8 } }, g.card),
            rec ? h("div", { style: { marginTop: "4px" } }, starRow(rec.bestStars, 20, false, false)) : null),
          h("span", { class: "go" }, "›"));
      })),
      footer());
  }

  // 05 Game Instruction
  function instruction(gameId) {
    const g = game(gameId);
    const big = !g.pose;
    const wide = window.innerWidth > 700;
    return screen("",
      header(null, "back", () => Router.pop()),
      h("div", { style: { marginTop: "-28px" } }, ribbon(g.title, "yellow", 290)),
      g.pose
        ? h("div", { style: { display: "flex", alignItems: "flex-start", width: "100%", margin: "14px 0" } },
            h("div", { style: { flex: "none" } }, mascot(g.pose, wide ? 210 : 150, true)),
            h("div", { style: { marginTop: "12px" } }, bubble(g.text, "left")))
        : h("div", { style: { margin: "22px 24px" } }, bubble(g.text, "bottom")),
      h("div", { class: "card", style: { width: "100%", padding: "14px", display: "flex", justifyContent: "center", gap: "14px", borderRadius: "20px" }, "aria-hidden": "true" },
        g.example.map((a) => art(a, { style: { width: big ? "72px" : "52px", height: big ? "72px" : "52px" } }))),
      h("p", { class: "caption" }, "Skill: " + g.skill),
      button("START", () => Router.push({ name: "gameplay", arg: gameId }), "", { style: { width: "200px" } }),
      footer());
  }

  // 07 Result (shared by all games)
  function result(r, outcome, onReplay) {
    const g = game(r.game);
    const n = r.stars;
    const title = n >= 2 ? g.result : "Good Try!";
    const pose = n === 3 ? "bee_starEyes" : n === 2 ? "bee_holdingStar" : "bee_shy";
    const words = n === 3 ? "Super focus! You're a star!" : n === 2 ? "Great looking! Can you get 3 stars?" : "Keep practising. You'll get even better!";
    const celebrate = outcome.newlyCompleted || (Progress.needsCelebration(g.mode) ? g.mode : null);
    const next = Progress.nextGame(r.game);
    const nextLabel = celebrate ? "Next" : next ? "Next Game" : "Your Journey";
    const goNext = () => {
      if (celebrate) Router.showLevelComplete(celebrate);
      else if (next) Router.showInstruction(next);
      else Router.showJourney();
    };
    Sound.play("win");
    const row = (ic, label, value) => h("div", { class: "row" }, ic, h("span", { class: "lbl body" }, label), h("span", { class: "num" }, value));
    return screen("",
      h("div", { style: { marginTop: "24px" } }, ribbon(title, "yellow", 300)),
      h("div", { style: { position: "relative", display: "grid", placeItems: "center" } },
        art("burst", { style: { position: "absolute", width: "220px", top: "-20px" } }), mascot(pose, 170, true)),
      starRow(n, 52, true, true),
      h("p", { class: "body", style: { textAlign: "center", margin: "4px 0" } }, words),
      h("div", { class: "card stats" },
        row(icon("target", "var(--amber)"), "Correct Answers", r.correct + "/" + r.total),
        row(icon("timer", "var(--amber)"), "Time Taken", FB.fmtTime(r.seconds)),
        row(art("shape_star", { style: { width: "24px", height: "24px" } }), "Score", r.points + " pts"),
        outcome.isNewBest ? h("div", { class: "best num" }, "New best score!") : null),
      h("div", { class: "row", style: { marginTop: "8px" } }, button("Replay", onReplay, "secondary"), button(nextLabel, goNext)),
      footer());
  }

  // S4 Level Completion
  function levelComplete(modeId) {
    const m = mode(modeId);
    const unlocked = modeId === "easy" ? "Medium" : modeId === "medium" ? "Hard" : null;
    Sound.play("level_complete");
    return screen("",
      h("div", { style: { marginTop: "40px" } }, ribbon(m.title + " Completed!", "yellow", 320)),
      h("div", { style: { position: "relative", display: "grid", placeItems: "center", margin: "10px 0" } },
        art("burst", { style: { position: "absolute", width: "250px", top: "-30px" } }), mascot("bee_cheering", 200, true)),
      h("div", { class: "card", style: { padding: "20px", textAlign: "center", width: "100%" } },
        h("div", { class: "heading" }, "You've finished " + m.title + " Adventures!"),
        unlocked ? h("div", { class: "body", style: { marginTop: "6px", display: "flex", gap: "8px", justifyContent: "center", alignItems: "center" } },
          icon("unlock", "var(--amber)"), unlocked + " Mode is now unlocked!")
          : h("div", { class: "body", style: { marginTop: "6px" } }, "You beat all 6 games. You're a FocusBee champion!")),
      h("div", { style: { height: "18px" } }),
      button("Continue", () => { Progress.markCelebrated(modeId); Router.showJourney(); }, "", { style: { width: "220px" } }),
      footer());
  }

  // 08 Your Journey / S5 Progress Map
  function journey(isMap) {
    const pos = { easy: [64, 15], medium: [32, 50], hard: [66, 85] };
    const map = h("div", { style: { position: "relative", width: "100%", height: "min(520px, 58vh)", margin: "6px 0" } });
    const svg = document.createElementNS("http://www.w3.org/2000/svg", "svg");
    svg.setAttribute("viewBox", "0 0 100 100"); svg.setAttribute("preserveAspectRatio", "none");
    Object.assign(svg.style, { position: "absolute", inset: "0", width: "100%", height: "100%" });
    svg.innerHTML = '<path d="M64 15 Q95 40 32 50 Q2 80 66 85" fill="none" stroke="#F3AD3B" stroke-width="1.2" stroke-linecap="round" stroke-dasharray="2 12" vector-effect="non-scaling-stroke" style="stroke-width:4px"/>';
    map.appendChild(svg);
    const size = "min(150px, 33vw, 26vh)";
    MODES.forEach((m) => {
      const unlocked = Progress.isUnlocked(m.id), done = Progress.isCompleted(m.id);
      const current = Progress.currentMode === m.id && !done;
      const [x, y] = pos[m.id];
      const tile = h("button", { "aria-label": m.title + " mode, " + (done ? "completed" : unlocked ? "unlocked" : "locked"),
        style: { position: "absolute", left: x + "%", top: y + "%", transform: "translate(-50%,-50%)", width: size, height: size, background: "none", border: 0, padding: 0, cursor: unlocked ? "pointer" : "default", opacity: unlocked ? 1 : .75 },
        onclick: () => { if (unlocked) Router.push({ name: "gameSelection", arg: m.id }); } },
        art(m.hex, { style: { width: "100%", height: "100%" } }),
        h("div", { style: { position: "absolute", inset: "0", display: "grid", placeContent: "center", justifyItems: "center" } },
          art(m.icon, { style: { width: "34%", height: "auto" } }), h("span", { class: "num", style: { fontSize: "clamp(15px, 4vw, 21px)" } }, m.title)),
        done ? h("span", { style: { position: "absolute", top: "2%", right: "2%", width: "26%", aspectRatio: "1", borderRadius: "50%", background: "var(--meadow)", border: "2px solid var(--brown)", display: "grid", placeItems: "center", color: "#fff" } }, icon("check"))
          : !unlocked ? h("span", { style: { position: "absolute", top: "2%", right: "2%", width: "26%", aspectRatio: "1", borderRadius: "50%", background: "var(--honey)", border: "2px solid var(--brown)", display: "grid", placeItems: "center" } }, icon("lock")) : null,
        current ? art("head_happy", { style: { position: "absolute", left: "-18%", top: "34%", width: "32%" } }) : null);
      map.appendChild(tile);
    });
    const cur = Progress.currentMode;
    const summary = Progress.isCompleted("hard") ? "You finished every mode. You're a FocusBee star!" :
      cur === "easy" ? "Start with the Easy games!" : cur === "medium" ? "Easy done! Keep going in Medium." : "Medium done! Hard mode is open.";
    return screen("",
      header("Your Journey", isMap ? "back" : "home", () => (isMap ? Router.pop() : Router.popToRoot())),
      map, h("p", { class: "body", style: { textAlign: "center" } }, summary), footer());
  }

  // S6 Settings
  function settings() {
    const toggleRow = (ic, label, get, set) => {
      const sw = h("span", { class: "switch" + (get() ? " on" : "") });
      const b = h("button", { class: "row-btn", role: "switch", "aria-checked": String(get()) },
        h("span", { class: "ico" }, icon(ic)), h("span", { class: "grow" }, label), sw);
      b.addEventListener("click", () => { Sound.unlock(); set(!get()); sw.classList.toggle("on", get()); b.setAttribute("aria-checked", String(get())); });
      return b;
    };
    const linkRow = (ic, label, go) => h("button", { class: "row-btn", onclick: go },
      h("span", { class: "ico" }, icon(ic)), h("span", { class: "grow" }, label), h("span", { class: "num", style: { color: "var(--amber)", fontSize: "26px" } }, "›"));
    return screen("",
      header("Settings", "back", () => Router.pop()),
      mascot("bee_singing", 130, true),
      h("div", { class: "card", style: { width: "100%", marginTop: "16px", borderRadius: "20px" } },
        toggleRow("speaker", "Sound Effects", () => Settings.effects, (v) => Settings.setEffects(v)),
        h("div", { class: "divider" }),
        toggleRow("music", "Background Music", () => Settings.music, (v) => Settings.setMusic(v))),
      h("div", { class: "card", style: { width: "100%", marginTop: "18px", borderRadius: "20px" } },
        linkRow("question", "How to Play", () => Router.push({ name: "howToPlay" })),
        h("div", { class: "divider" }),
        linkRow("map", "Your Journey", () => Router.push({ name: "progressMap" })),
        h("div", { class: "divider" }),
        linkRow("info", "About FocusBee", () => Router.push({ name: "about" }))),
      h("div", { class: "card", style: { width: "100%", marginTop: "18px", borderRadius: "20px", background: "var(--pale-blue)" } },
        toggleRow("lock", "Exhibition mode: all modes open", () => Settings.exhibition, (v) => Settings.setExhibition(v))),
      footer());
  }

  // About FocusBee
  function about() {
    const view = screen("",
      header("About", "back", () => Router.pop()),
      art("logo_focusbee", { alt: "FocusBee", style: { width: "240px" } }),
      mascot("bee_love", 130, true),
      h("p", { class: "body", style: { textAlign: "center" } }, "FocusBee helps primary-school children practise visual attention: looking closely, searching, matching, tracing paths, comparing and remembering, through six short mini-games."),
      h("div", { class: "card stats" }, FB.GAMES.map((g) => h("div", { class: "row" }, h("span", { class: "lbl body" }, g.title), h("span", { class: "caption" }, g.skill)))),
      h("div", { class: "card", style: { width: "100%", padding: "16px", textAlign: "center", background: "var(--pale-blue)", marginTop: "16px" } },
        h("div", { class: "heading" }, "Credits"),
        h("div", { class: "caption" }, "Concept, mascot, illustrations and design: Belle"),
        h("div", { class: "caption" }, "Diploma in Multimedia final-year project"),
        h("div", { class: "caption" }, "iOS app built with Swift and SwiftUI · web version for the exhibition"),
        h("div", { class: "caption" }, "Font: Baloo 2 by Ek Type (SIL Open Font License)")),
      h("div", { style: { height: "18px" } }),
      button([icon("restart"), "Reset progress"], () => {
        const o = confirmOverlay({ pose: "bee_nervous", title: "Reset progress?", text: "All stars and unlocked modes will be cleared.", small: "This can't be undone.",
          onNo: () => o.remove(), onYes: () => { Progress.reset(); o.remove(); Router.render(); } });
        document.body.appendChild(o);
      }, "secondary"),
      footer());
    return view;
  }

  window.Screens = { start, howToPlay, selectMode, gameSelection, instruction, result, levelComplete, journey, settings, about, screen };
})();
