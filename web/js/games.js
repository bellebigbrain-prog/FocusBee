/* FocusBee web – the six mini-games and the shared game frame.
   Rules, rounds and layouts are the same as the iOS app. */
(function () {
  "use strict";
  const { h, icon, art, iconButton, feedbackOverlay, pauseOverlay, confirmOverlay } = UI;
  const { Router, Progress, GameSession, Haptics, game, rand, pick, shuffle, fmtTime } = FB;

  // =====================================================================
  // Shared frame (06 Gameplay): pause, title, counter, progress, play
  // area, points + timer, overlays, then the Result screen.
  // =====================================================================
  function frame(gameId, makeController, route) {
    const g = game(gameId);
    const host = h("div");
    let ctrl, session, outcome = null, overlayEl = null, overlayKey = null;

    const counter = h("div", { class: "counter num" });
    const bar = h("div");
    const points = h("span", { class: "num" });
    const clock = h("span", { class: "num" });
    const play = h("div", { class: "play" });
    const gameView = Screens.screen("game",
      h("div", { class: "hud" },
        iconButton("pause", "Pause", () => session.pause()),
        h("h1", { class: "heading" }, g.title),
        counter),
      h("div", { class: "progress", role: "progressbar", "aria-label": "Progress" }, bar),
      play,
      h("div", { class: "card scorebar" },
        h("span", {}, art("shape_star"), points),
        h("span", {}, icon("clock"), clock)));

    function showOverlay(key, make) {
      if (overlayKey === key) return;
      if (overlayEl) overlayEl.remove();
      overlayKey = key; overlayEl = key ? make() : null;
      if (overlayEl) document.body.appendChild(overlayEl);
    }

    function update() {
      if (session.finished) {
        showOverlay(null);
        if (!outcome) outcome = Progress.saveResult(session.result);
        host.replaceChildren(Screens.result(session.result, outcome, replay));
        window.scrollTo(0, 0);
        return;
      }
      if (!gameView.isConnected) host.replaceChildren(gameView);
      counter.textContent = (ctrl.counter ? ctrl.counter() : session.displayRound) + "/" + session.total;
      counter.setAttribute("aria-label", "Round " + counter.textContent);
      bar.style.width = (session.progress * 100) + "%";
      points.textContent = session.points + " pts";
      ctrl.render(play);

      if (session.confirmExit) {
        showOverlay("exit", () => confirmOverlay({ pose: "bee_crown", title: "Exit Game?", text: "Are you sure you want to leave?",
          small: "Your progress in this game won't be saved.",
          onNo: () => { session.confirmExit = false; update(); },
          onYes: () => { showOverlay(null); Router.popTo("gameSelection", g.mode); } }));
      } else if (session.paused) {
        showOverlay("pause", () => pauseOverlay({
          onResume: () => session.resume(),
          onRestart: () => { showOverlay(null); restart(); },
          onHowToPlay: () => { showOverlay(null); overlayKey = "away"; Router.push({ name: "howToPlay" }); },
          onExit: () => { session.confirmExit = true; update(); } }));
      } else if (session.feedback) {
        showOverlay("fb-" + session.feedback + "-" + session.round, () => feedbackOverlay(session.feedback, () => ctrl.dismiss()));
      } else {
        showOverlay(null);
      }
    }

    function restart() { outcome = null; ctrl.restart(); session.reset(); update(); }
    function replay() { restart(); window.scrollTo(0, 0); }

    ctrl = makeController();
    session = ctrl.session;
    session.onChange = update;
    ctrl.onChange = update;

    // Timer display + cleanup when the game leaves the stack
    const tick = setInterval(() => {
      if (!Router.stack.includes(route)) { clearInterval(tick); showOverlay(null); if (ctrl.stop) ctrl.stop(); return; }
      clock.textContent = fmtTime(session.elapsed());
      if (Router.current === route && overlayKey === "away") { overlayKey = null; update(); }
    }, 250);
    clock.textContent = "00:00";

    host.debug = () => (ctrl.debug ? ctrl.debug() : null);
    host.pauseGame = () => { if (!session.finished) session.pause(); else Router.pop(); };
    host.replaceChildren(gameView);
    requestAnimationFrame(update);          // measure the screen once it's on the page
    window.addEventListener("resize", () => {
      if (gameView.isConnected && !session.finished) { if (ctrl.invalidate) ctrl.invalidate(); update(); }
    });
    return host;
  }

  // =====================================================================
  // 1. Find the Target – Object Discrimination
  // =====================================================================
  const TARGETS = [
    ["shape_star", "yellow star", "yellow", "shape"], ["shape_square", "yellow square", "yellow", "shape"],
    ["shape_hexagon", "yellow hexagon", "yellow", "shape"], ["shape_heart", "pink heart", "pink", "shape"],
    ["shape_circle", "blue circle", "blue", "shape"], ["shape_triangle", "orange triangle", "orange", "shape"],
    ["shape_leaf", "green leaf", "green", "plant"], ["clover", "green clover", "green", "plant"],
    ["flower_pink", "pink flower", "pink", "plant"], ["daisy", "white daisy", "white", "plant"],
    ["apple", "red apple", "red", "food"], ["honey_jar", "honey jar", "yellow", "food"],
    ["mushroom_red", "red mushroom", "red", "mushroom"], ["mushroom_orange", "orange mushroom", "orange", "mushroom"],
    ["beehive", "beehive", "yellow", "hive"],
  ].map(([art, name, colour, kind]) => ({ art, name, colour, kind }));

  function findTheTarget() {
    const session = new GameSession("findTheTarget");
    let rounds, feedback = {};
    const make = () => {
      const targets = shuffle(TARGETS);
      return Array.from({ length: session.total }, (_, i) => {
        const t = targets[i % targets.length];
        const others = TARGETS.filter((x) => x !== t);
        const want = i < 3 ? 1 : i < 7 ? 2 : 3;
        const picked = shuffle(others.filter((x) => x.colour === t.colour || x.kind === t.kind)).slice(0, want);
        const rest = shuffle(others.filter((x) => !picked.includes(x))).slice(0, 5 - picked.length);
        return { target: t, choices: shuffle(picked.concat(rest, [t])) };
      });
    };
    rounds = make();
    const ctrl = {
      session,
      render(play) {
        const r = rounds[Math.min(session.round, rounds.length - 1)];
        const side = Math.max(70, Math.min(150, (Math.min(play.clientWidth || 340, 520) - 32) / 3, ((play.clientHeight || 400) - 90) / 2));
        play.replaceChildren(
          h("div", { class: "pill prompt-text", role: "heading" }, "Find the " + r.target.name + "!"),
          h("div", { style: { display: "grid", gridTemplateColumns: `repeat(3, ${side}px)`, gap: "16px", margin: "auto 0" } },
            r.choices.map((item) => h("button", { class: "tile " + (feedback[item.art] || ""), "aria-label": item.name,
              style: { width: side + "px", height: side + "px", padding: (side * 0.14) + "px" }, onclick: () => tap(item, r) }, art(item.art)))));
      },
      dismiss() { feedback = {}; session.dismissFeedback(); },
      restart() { rounds = make(); feedback = {}; },
    };
    function tap(item, r) {
      if (!session.canInteract) return;
      const ok = item === r.target;
      feedback = { [item.art]: ok ? "correct" : "wrong" };
      ok ? Haptics.correct() : Haptics.tryAgain();
      session.answer(ok);
    }
    return ctrl;
  }

  // =====================================================================
  // 2. Bee-Spotter – Visual Search
  // =====================================================================
  const FACES = ["head_happy", "head_laughing", "head_starEyes", "head_surprised", "head_worried", "head_sleepy"];

  function gardenBackground(horizon) {
    return [h("div", { style: { position: "absolute", inset: "0", background: "var(--pale-blue)" } }),
      h("div", { style: { position: "absolute", left: "-30%", width: "160%", top: (horizon * 100 - 5) + "%", height: "165%", borderRadius: "50%", background: "var(--meadow-tint)" } })];
  }
  function placed(p, extraStyle) {
    return art(p.art, { style: Object.assign({ position: "absolute", left: (p.x * 100) + "%", top: (p.y * 100) + "%", width: (p.w * 100) + "%", height: "auto",
      transform: "translate(-50%,-50%)" + (p.flip ? " scaleX(-1)" : ""), pointerEvents: "none" }, extraStyle || {}) });
  }
  const sceneBox = (extra) => ({ position: "relative", aspectRatio: "3 / 4", overflow: "hidden", border: "2.5px solid var(--brown)", borderRadius: "20px", ...extra });

  function beeSpotter() {
    const session = new GameSession("beeSpotter", 5);
    let scene, bees, found;
    const make = () => {
      scene = pick(FB_DATA.gardens);
      bees = shuffle(scene.spots).slice(0, 5).map((s, i) => ({ id: i, spot: s, face: pick(FACES) }));
      found = new Set();
    };
    make();
    const ctrl = {
      session,
      counter: () => found.size,
      render(play) {
        const left = bees.length - found.size;
        const prompt = left === 0 ? "You found them all!" : left === 1 ? "Find the last hidden bee!" : "Find the hidden bees! " + left + " left";
        const maxH = Math.max(260, (play.clientHeight || 480) - 70);
        const bw = Math.min(play.clientWidth || 340, maxH * 0.75);
        const box = h("div", { style: sceneBox({ width: bw + "px", height: (bw / 0.75) + "px", aspectRatio: "auto" }), role: "group", "aria-label": scene.name + " garden" }, gardenBackground(scene.horizon));
        for (let layer = 0; layer <= 4; layer++) {
          scene.props.filter((p) => p.layer === layer).forEach((p) => box.appendChild(placed(p)));
          bees.filter((b) => b.spot.layer === layer && !found.has(b.id)).forEach((b) => {
            const btn = h("button", { "aria-label": "Hidden bee", style: { position: "absolute", left: (b.spot.x * 100) + "%", top: (b.spot.y * 100) + "%",
              width: `max(48px, ${b.spot.size * 100}%)`, aspectRatio: "1", transform: "translate(-50%,-50%)", background: "none", border: 0, padding: 0, cursor: "pointer", display: "grid", placeItems: "center" },
              onclick: (e) => { e.stopPropagation(); tapBee(b); } },
              art(b.face, { style: { width: (b.spot.size * bw) + "px", flex: "none", transform: `rotate(${b.spot.tilt}deg)` } }));
            box.appendChild(btn);
          });
        }
        bees.filter((b) => found.has(b.id)).forEach((b) => {
          box.appendChild(h("div", { style: { position: "absolute", left: (b.spot.x * 100) + "%", top: (b.spot.y * 100) + "%", width: (b.spot.size * 170) + "%", aspectRatio: "1",
            transform: "translate(-50%,-50%)", borderRadius: "50%", background: "rgba(248,220,117,.55)", border: "3px solid var(--amber)", display: "grid", placeItems: "center", pointerEvents: "none" }, "aria-label": "Bee found" },
            art(b.face, { style: { width: "68%" } })));
        });
        box.addEventListener("click", () => miss());
        play.replaceChildren(h("div", { class: "pill prompt-text" }, prompt), box);
      },
      dismiss() { session.dismissFeedback(); },
      restart() { make(); },
    };
    function tapBee(b) { if (!session.canInteract || found.has(b.id)) return; found.add(b.id); Haptics.correct(); session.answer(true); }
    function miss() { if (!session.canInteract) return; Haptics.tryAgain(); session.answer(false); }
    return ctrl;
  }

  // =====================================================================
  // 3. Match the Shape – Shape Recognition
  // =====================================================================
  const KINDS = ["star", "heart", "circle", "triangle", "square", "hexagon", "leaf"];
  const COLOURS = ["yellow", "orange", "pink", "blue", "green", "purple"];
  const ALL_SHAPES = KINDS.flatMap((k) => COLOURS.map((c) => ({ kind: k, colour: c, art: `match_${k}_${c}`, name: `${c} ${k}` })));

  function matchTheShape() {
    const session = new GameSession("matchTheShape");
    let rounds, feedback = {};
    const make = () => {
      let prev = null;
      return Array.from({ length: session.total }, (_, i) => {
        const ex = pick(ALL_SHAPES.filter((s) => s !== prev)); prev = ex;
        const others = ALL_SHAPES.filter((s) => s !== ex);
        const sameShape = shuffle(others.filter((s) => s.kind === ex.kind));
        const sameColour = shuffle(others.filter((s) => s.colour === ex.colour));
        const different = shuffle(others.filter((s) => s.kind !== ex.kind && s.colour !== ex.colour));
        const d = i < 3 ? different.slice(0, 2) : i < 7 ? [sameShape[0], different[0]] : [sameShape[0], sameColour[0]];
        return { example: ex, options: shuffle(d.concat([ex])) };
      });
    };
    rounds = make();
    const ctrl = {
      session,
      render(play) {
        const r = rounds[Math.min(session.round, rounds.length - 1)];
        const wide = (play.clientWidth || 340) > 500;
        const ex = wide ? 190 : 140, opt = wide ? 150 : Math.min(100, ((play.clientWidth || 340) - 40) / 3);
        play.replaceChildren(
          h("div", { class: "pill prompt-text" }, "Find the same shape and colour!"),
          h("div", { class: "card", role: "img", "aria-label": "Example: " + r.example.name,
            style: { width: ex + "px", height: ex + "px", padding: (ex * 0.16) + "px", background: "var(--pale-blue)", boxShadow: "0 4px 0 0 var(--sky-edge), 0 4px 0 2.5px var(--brown)" } },
            art(r.example.art, { style: { width: "100%", height: "100%" } })),
          h("div", { style: { color: "var(--amber)", width: "28px" } }, icon("back", "var(--amber)")),
          h("div", { style: { display: "flex", gap: "16px" } }, r.options.map((o) =>
            h("button", { class: "tile " + (feedback[o.art] || ""), "aria-label": o.name, style: { width: opt + "px", height: opt + "px", padding: (opt * 0.14) + "px" }, onclick: () => tap(o, r) }, art(o.art)))));
        play.children[2].firstChild.style.transform = "rotate(-90deg)";
      },
      dismiss() { feedback = {}; session.dismissFeedback(); },
      restart() { rounds = make(); feedback = {}; },
    };
    function tap(o, r) {
      if (!session.canInteract) return;
      const ok = o === r.example;
      feedback = { [o.art]: ok ? "correct" : "wrong" };
      ok ? Haptics.correct() : Haptics.tryAgain();
      session.answer(ok);
    }
    return ctrl;
  }

  // =====================================================================
  // 4. Nectar Trail – Path Tracing (honeycomb with exactly one route)
  // =====================================================================
  const ROWS = 7, COLS = 5;
  const key = (c) => c[0] + "," + c[1];
  function neighbours([r, q]) {
    const odd = r % 2;
    return [[0, -1], [0, 1], [-1, -1 + odd], [-1, odd], [1, -1 + odd], [1, odd]]
      .map(([a, b]) => [r + a, q + b]).filter(([x, y]) => x >= 0 && x < ROWS && y >= 0 && y < COLS);
  }
  const areNeighbours = (a, b) => neighbours(a).some((n) => key(n) === key(b));
  function trailSpec(i) { return i < 3 ? [[7, 8], 1, [2, 2]] : i < 7 ? [[8, 10], 2, [2, 3]] : [[10, 13], 3, [2, 3]]; }
  function makeTrail(i) {
    const [[lo, hi], nbr, [blo, bhi]] = trailSpec(i);
    for (let attempt = 0; attempt < 500; attempt++) {
      const path = [[ROWS - 1, rand(COLS)]]; const inPath = (c) => path.some((p) => key(p) === key(c));
      let ok = false;
      for (let step = 0; step < 40; step++) {
        const cur = path[path.length - 1];
        if (cur[0] === 0 && path.length >= lo && path.length <= hi) { ok = true; break; }
        if (path.length >= hi) break;
        const cands = neighbours(cur).filter((n) => !inPath(n) && neighbours(n).every((m) => key(m) === key(cur) || !inPath(m)));
        if (!cands.length) break;
        const weights = cands.map((n) => (n[0] < cur[0] ? 3 : n[0] === cur[0] ? 2 : 1));
        let roll = rand(weights.reduce((a, b) => a + b, 0)), chosen = cands[cands.length - 1];
        for (let k = 0; k < cands.length; k++) { if (roll < weights[k]) { chosen = cands[k]; break; } roll -= weights[k]; }
        path.push(chosen);
      }
      if (!ok) continue;
      const taken = new Set(path.map(key)); const branches = [];
      for (let b = 0; b < nbr; b++) {
        let made = null;
        for (let t = 0; t < 50 && !made; t++) {
          let cur = path[1 + rand(path.length - 3)]; const br = []; const len = blo + rand(bhi - blo + 1); let good = true;
          for (let k = 0; k < len; k++) {
            const inBr = (c) => br.some((x) => key(x) === key(c));
            const cands = neighbours(cur).filter((n) => !taken.has(key(n)) && !inBr(n) &&
              neighbours(n).every((m) => key(m) === key(cur) || (!taken.has(key(m)) && !inBr(m))));
            if (!cands.length) { good = false; break; }
            cur = pick(cands); br.push(cur);
          }
          if (good) made = br;
        }
        if (!made) break;
        branches.push(made); made.forEach((c) => taken.add(key(c)));
      }
      if (branches.length < nbr) continue;
      return { path, trail: taken };
    }
    const path = Array.from({ length: ROWS }, (_, r) => [ROWS - 1 - r, 2]);
    return { path, trail: new Set(path.map(key)) };
  }

  function nectarTrail() {
    const session = new GameSession("nectarTrail");
    let boards, pos, wrong, board = null, boardRound = -1, tiles = {}, beeImg, flowerImg, layout;
    const make = () => { boards = Array.from({ length: session.total }, (_, i) => makeTrail(i)); pos = 0; wrong = null; boardRound = -1; };
    make();
    const current = () => boards[Math.min(session.round, boards.length - 1)];
    const visited = () => new Set(current().path.slice(0, pos + 1).map(key));
    const reached = () => pos >= current().path.length - 1;

    function computeLayout(w, hgt) {
      const s3 = Math.sqrt(3);
      const r = Math.max(10, Math.min(w / ((COLS + 0.5) * s3), hgt / ((ROWS - 1) * 1.5 + 2)));
      const tw = s3 * r, gw = (COLS + 0.5) * tw, gh = ((ROWS - 1) * 1.5 + 2) * r;
      const ox = (w - gw) / 2, oy = (hgt - gh) / 2;
      return { r, tw, center: ([row, col]) => [ox + tw / 2 + col * tw + (row % 2 ? tw / 2 : 0), oy + r + row * 1.5 * r] };
    }
    function cellAt(x, y) {
      let best = null, bd = Infinity;
      for (let r = 0; r < ROWS; r++) for (let c = 0; c < COLS; c++) {
        const [cx, cy] = layout.center([r, c]); const d = Math.hypot(cx - x, cy - y);
        if (d < bd) { bd = d; best = [r, c]; }
      }
      return bd <= layout.r ? best : null;
    }
    function touch(cell, dragging) {
      if (!session.canInteract || reached()) return;
      const b = current(), bee = b.path[pos], v = visited();
      if (key(cell) === key(bee) || v.has(key(cell))) return;
      if (key(cell) === key(b.path[pos + 1])) {
        pos++;
        if (reached()) { Haptics.correct(); refresh(); session.answer(true); } else { Haptics.tap(); refresh(); }
        return;
      }
      if (b.trail.has(key(cell)) && areNeighbours(cell, bee)) { wrong = key(cell); Haptics.tryAgain(); refresh(); session.answer(false); return; }
      if (!dragging && beeImg) { beeImg.classList.remove("wiggle"); void beeImg.offsetWidth; beeImg.classList.add("wiggle"); }
    }
    function refresh() {
      if (!board) return;
      const b = current(), v = visited();
      Object.entries(tiles).forEach(([k, img]) => {
        const name = k === wrong ? "hex_pink" : v.has(k) ? "hex_green" : b.trail.has(k) ? "hex_gold" : "hex_cream";
        const src = "assets/art/" + name + ".png"; if (!img.src.endsWith(src)) img.src = src;
        img.style.opacity = b.trail.has(k) ? 1 : 0.4;
      });
      const [bx, by] = layout.center(b.path[pos]);
      beeImg.style.left = bx + "px"; beeImg.style.top = by + "px";
    }
    function buildBoard(play) {
      const prompt = h("div", { class: "pill prompt-text" }, "Help FocusBee reach the flower!");
      board = h("div", { style: { position: "relative", width: "100%", flex: "1", minHeight: "260px", touchAction: "none" }, role: "group", "aria-label": "Honeycomb trail" });
      play.replaceChildren(prompt, board);
      const w = board.clientWidth || 340, hh = board.clientHeight || 400;
      layout = computeLayout(w, hh); tiles = {};
      const b = current();
      for (let r = 0; r < ROWS; r++) for (let c = 0; c < COLS; c++) {
        const [x, y] = layout.center([r, c]);
        const img = art("hex_cream", { style: { position: "absolute", left: x + "px", top: y + "px", width: (layout.tw * 0.97) + "px", height: (layout.r * 2 * 0.97) + "px", transform: "translate(-50%,-50%)", pointerEvents: "none" } });
        tiles[key([r, c])] = img; board.appendChild(img);
      }
      const [fx, fy] = layout.center(b.path[b.path.length - 1]);
      flowerImg = art("flower_pink", { style: { position: "absolute", left: fx + "px", top: fy + "px", width: (layout.tw * 0.62) + "px", transform: "translate(-50%,-50%)", pointerEvents: "none" } });
      beeImg = art("head_happy", { style: { position: "absolute", width: (layout.tw * 0.66) + "px", transform: "translate(-50%,-50%)", pointerEvents: "none", transition: "left .25s ease, top .25s ease" } });
      board.append(flowerImg, beeImg);
      // Tap or drag along the trail
      let down = false, moved = false, last = null, sx = 0, sy = 0;
      const local = (e) => { const rc = board.getBoundingClientRect(); return [e.clientX - rc.left, e.clientY - rc.top]; };
      board.addEventListener("pointerdown", (e) => { down = true; moved = false; last = null; [sx, sy] = local(e); try { board.setPointerCapture(e.pointerId); } catch (_) {} });
      board.addEventListener("pointermove", (e) => {
        if (!down) return; const [x, y] = local(e);
        if (Math.hypot(x - sx, y - sy) > 8) moved = true;
        const c = cellAt(x, y); if (moved && c && key(c) !== last) { last = key(c); touch(c, true); }
      });
      board.addEventListener("pointerup", (e) => { if (down && !moved) { const c = cellAt(...local(e)); if (c) touch(c, false); } down = false; });
      board.addEventListener("pointercancel", () => { down = false; });
      boardRound = session.round;
      refresh();
    }
    const ctrl = {
      session,
      render(play) {
        if (session.round !== boardRound || !board || !play.contains(board)) {
          play.replaceChildren();
          requestAnimationFrame(() => buildBoard(play));
        } else refresh();
      },
      dismiss() { const before = session.round; wrong = null; session.dismissFeedback(); if (session.round !== before) pos = 0; refresh(); },
      restart() { make(); board = null; },
      invalidate() { boardRound = -1; },
      debug() { const b = current(); return b.path.slice(pos + 1).map((c) => { const [x, y] = layout.center(c); return { x, y }; }); },
    };
    return ctrl;
  }

  // =====================================================================
  // 5. Spot the Difference – Visual Comparison
  // =====================================================================
  function spotTheDifference() {
    const session = new GameSession("spotTheDifference", 5);
    let pic, active, found;
    const make = () => { pic = pick(FB_DATA.pictures); active = shuffle(pic.diffs.map((d, i) => ({ ...d, id: i }))).slice(0, 5); found = new Set(); };
    make();
    const anchor = (d) => d.extra || pic.props[d.prop];
    const scaleOf = (d) => (d.kind === "bigger" ? 1.35 : 1);
    const radius = (d, w) => Math.max(anchor(d).w * w * scaleOf(d) * 0.55, 13);        // circle drawn
    const hitRadius = (d, w) => Math.max(anchor(d).w * w * scaleOf(d) * 0.62, 24);     // tap area

    function picture(right) {
      const box = h("div", { style: sceneBox({ flex: "1", minWidth: "0", cursor: "pointer" }), role: "button", "aria-label": right ? "Second picture" : "First picture" }, gardenBackground(pic.horizon));
      pic.props.forEach((p, i) => {
        let shown = p, scale = 1;
        const d = right ? active.find((x) => x.prop === i) : null;
        if (d) {
          if (d.kind === "missing") return;
          if (d.kind === "flipped") shown = { ...p, flip: !p.flip };
          if (d.kind === "bigger") scale = 1.35;
          if (d.kind === "swapped") shown = { ...p, art: d.to };
        }
        box.appendChild(placed({ ...shown, w: shown.w * scale }));
      });
      if (right) active.filter((d) => d.kind === "extra").forEach((d) => box.appendChild(placed(d.extra)));
      requestAnimationFrame(() => {
        const w = box.clientWidth;
        active.filter((d) => found.has(d.id)).forEach((d) => {
          const a = anchor(d), r = radius(d, w);
          box.appendChild(h("div", { style: { position: "absolute", left: (a.x * 100) + "%", top: (a.y * 100) + "%", width: 2 * r + "px", height: 2 * r + "px", transform: "translate(-50%,-50%)",
            borderRadius: "50%", border: "3px solid var(--amber)", boxShadow: "0 0 0 1.5px var(--brown), inset 0 0 0 1.5px var(--brown)", pointerEvents: "none", animation: "popIn .3s" } }));
        });
      });
      box.addEventListener("click", (e) => {
        if (!session.canInteract) return;
        const rc = box.getBoundingClientRect(); const x = e.clientX - rc.left, y = e.clientY - rc.top;
        const dist = (d) => Math.hypot(anchor(d).x * rc.width - x, anchor(d).y * rc.height - y);
        const hits = active.filter((d) => dist(d) <= hitRadius(d, rc.width)).sort((a, b) => dist(a) - dist(b));
        const closest = hits[0];
        if (closest && found.has(closest.id)) return;
        if (closest) { found.add(closest.id); Haptics.correct(); session.answer(true); }
        else { Haptics.tryAgain(); session.answer(false); }
      });
      return box;
    }
    const ctrl = {
      session,
      counter: () => found.size,
      debug() { return active.filter((d) => !found.has(d.id)).map((d) => ({ x: anchor(d).x, y: anchor(d).y })); },
      render(play) {
        const left = active.length - found.size;
        const prompt = left === 0 ? "You found them all!" : left === 1 ? "Find the last difference!" : "Find " + left + " differences!";
        const maxH = Math.max(220, play.clientHeight - 70);
        const maxW = Math.min(play.clientWidth || 340, (maxH * 0.75) * 2 + 12);
        play.replaceChildren(h("div", { class: "pill prompt-text" }, prompt),
          h("div", { style: { display: "flex", gap: "12px", width: maxW + "px", maxWidth: "100%" } }, picture(false), picture(true)));
      },
      dismiss() { session.dismissFeedback(); },
      restart() { make(); },
    };
    return ctrl;
  }

  // =====================================================================
  // 6. Queen's Pattern – Pattern Memory (confirmed mechanic, unchanged)
  //    watch tiles one by one → hold → hide → empty slots → choose colours
  //    in order → check → Correct / Try Again (same pattern again) → result
  // =====================================================================
  const HONEY = ["pink", "blue", "green", "purple", "cream", "gold"];
  const LENGTHS = [3, 3, 4, 4, 5];

  function queensPattern() {
    const session = new GameSession("queensPattern", LENGTHS.length);
    let seqs, phase, revealed, answer, results, token = 0, timer = null;
    const makeSeqs = () => LENGTHS.map((n) => { const p = []; for (let i = 0; i < n; i++) p.push(pick(HONEY.filter((c) => c !== p[p.length - 1]))); return p; });
    seqs = makeSeqs();
    const seq = () => seqs[Math.min(session.round, seqs.length - 1)];

    // Plays the pattern; waits while paused or while feedback is showing.
    function playPattern() {
      const my = ++token; clearInterval(timer);
      phase = "watching"; revealed = 0; answer = []; results = null; ctrl.onChange && ctrl.onChange();
      const steps = seq().map(() => 0.8).concat([2.0]); let i = 0, left = steps[0];
      timer = setInterval(() => {
        if (my !== token) { clearInterval(timer); return; }
        if (session.paused || session.feedback) return;
        left -= 0.1;
        if (left > 0) return;
        if (i < seq().length) { revealed = i + 1; Haptics.tap(); }
        i++;
        if (i >= steps.length) { clearInterval(timer); phase = "repeating"; }
        else left = steps[i];
        ctrl.onChange && ctrl.onChange();
      }, 100);
    }
    function choose(c) {
      if (phase !== "repeating" || !session.canInteract || answer.length >= seq().length) return;
      answer.push(c); Haptics.tap();
      if (answer.length === seq().length) {
        phase = "checking"; results = answer.map((x, k) => x === seq()[k]);
        const ok = results.every(Boolean); ok ? Haptics.correct() : Haptics.tryAgain();
        const my = token;
        ctrl.onChange();
        const wait = setInterval(() => {
          if (my !== token) { clearInterval(wait); return; }
          if (session.paused) return;
          clearInterval(wait); session.answer(ok);
        }, 700);
        return;
      }
      ctrl.onChange();
    }
    function undo() { if (phase === "repeating" && session.canInteract && answer.length) { answer.pop(); ctrl.onChange(); } }

    const ctrl = {
      session,
      render(play) {
        const s = seq();
        const W = Math.min(play.clientWidth || 340, 520);
        const tile = Math.min(64, (W - 32 - 32) / 5), sw = Math.min(64, (W - 40) / 6);
        const showing = (k) => (phase === "watching" && k < revealed) || phase === "checking";
        const watch = h("div", { class: "card", style: { width: "100%", padding: "14px", textAlign: "center", borderRadius: "20px" } },
          h("div", { class: "prompt-text" }, phase === "watching" ? "Watch the pattern!" : "Remember it?"),
          h("div", { style: { display: "flex", gap: "8px", justifyContent: "center", marginTop: "10px" }, role: "img",
            "aria-label": phase === "repeating" ? "Pattern hidden" : "Pattern: " + s.slice(0, phase === "watching" ? revealed : s.length).join(", ") },
            s.map((c, k) => h("div", { style: { position: "relative", width: tile + "px", height: tile + "px", transition: "transform .25s", transform: showing(k) ? "scale(1)" : "scale(.9)" } },
              art(showing(k) ? "hex_" + c : "hex_cream", { style: { width: "100%", height: "100%", opacity: showing(k) ? 1 : .55 } }),
              !showing(k) && phase !== "watching" ? h("span", { style: { position: "absolute", inset: 0, display: "grid", placeItems: "center", fontFamily: "var(--display)", fontWeight: 800, fontSize: (tile * .4) + "px", opacity: .6 } }, "?") : null))));
        const undoBtn = h("button", { class: "icon-btn", "aria-label": "Undo last colour", style: { width: "44px", height: "44px", background: "var(--honey)", opacity: answer.length && phase === "repeating" ? 1 : .4 }, onclick: undo }, icon("undo"));
        const rep = h("div", { class: "card", style: { width: "100%", padding: "14px", borderRadius: "20px", opacity: phase === "watching" ? .5 : 1 } },
          h("div", { style: { display: "flex", alignItems: "center", justifyContent: "space-between" } }, h("span", { class: "prompt-text" }, "Repeat the pattern!"), undoBtn),
          h("div", { style: { display: "flex", gap: "8px", justifyContent: "center", marginTop: "8px" } },
            s.map((_, k) => h("div", { "aria-label": "Slot " + (k + 1) + ": " + (answer[k] || "empty"),
              style: { position: "relative", width: tile + "px", height: tile + "px", borderRadius: "12px", border: answer[k] ? "none" : "2px dashed rgba(74,46,16,.45)" } },
              answer[k] ? art("hex_" + answer[k], { style: { width: "100%", height: "100%", animation: "pop .25s" } }) : null,
              results ? h("span", { style: { position: "absolute", right: "-6px", top: "-6px", width: "24px", height: "24px", borderRadius: "50%", display: "grid", placeItems: "center", color: "#fff",
                background: results[k] ? "var(--meadow)" : "var(--pink-edge)", border: "1.5px solid var(--brown)" } }, icon(results[k] ? "check" : "close")) : null))));
        const can = phase === "repeating" && session.canInteract && answer.length < s.length;
        const pal = h("div", { style: { display: "flex", gap: "8px", justifyContent: "center", opacity: can ? 1 : .45 } },
          HONEY.map((c) => h("button", { "aria-label": c, disabled: !can, style: { width: Math.max(44, sw) + "px", height: Math.max(44, sw) + "px", padding: 0, border: 0, background: "none", cursor: "pointer" }, onclick: () => choose(c) },
            art("hex_" + c, { style: { width: "100%", height: "100%" } }))));
        play.replaceChildren(watch, rep, pal);
      },
      dismiss() { session.dismissFeedback(); if (!session.finished) playPattern(); },
      restart() { seqs = makeSeqs(); token++; setTimeout(playPattern, 0); },
      stop() { token++; clearInterval(timer); },
      debug() { return { phase, seq: seq() }; },
    };
    phase = "watching"; revealed = 0; answer = []; results = null;
    setTimeout(playPattern, 300);
    return ctrl;
  }

  const MAKERS = { findTheTarget, beeSpotter, matchTheShape, nectarTrail, spotTheDifference, queensPattern };
  window.Games = { frame: (id, route) => frame(id, MAKERS[id], route) };
})();
