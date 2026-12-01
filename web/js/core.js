/* FocusBee web – core: games catalogue, scoring, saved progress, settings,
   sound, game session and router. Same rules as the iOS app. */
(function () {
  "use strict";

  // ---------- Modes and games ----------
  const MODES = [
    { id: "easy",   title: "Easy",   icon: "daisy",      hex: "hex_gold" },
    { id: "medium", title: "Medium", icon: "leaf_light", hex: "hex_green" },
    { id: "hard",   title: "Hard",   icon: "crown",      hex: "hex_pink" },
  ];

  const GAMES = [
    { id: "findTheTarget", mode: "easy", title: "Find the Target", skill: "Object Discrimination", rounds: 10,
      card: "Find the matching object!", icon: "bee_magnifier", pose: "bee_magnifier",
      text: "Look carefully! Can you find the matching object?", example: ["shape_star", "shape_heart", "shape_star"], result: "Great Job!" },
    { id: "beeSpotter", mode: "easy", title: "Bee-Spotter", skill: "Visual Search", rounds: 5,
      card: "Spot the hidden bees!", icon: "bee_peekGrass", pose: "bee_peekGrass",
      text: "Spot all the hidden bees in the garden!", example: ["bush_daisy", "bush_pinkFlowers"], result: "Amazing!" },
    { id: "matchTheShape", mode: "medium", title: "Match the Shape", skill: "Shape Recognition", rounds: 10,
      card: "Find the shape that matches!", icon: "shape_triangle", pose: null,
      text: "Find the shape that matches the example!", example: ["shape_triangle", "shape_circle", "shape_square"], result: "Great Job!" },
    { id: "nectarTrail", mode: "medium", title: "Nectar Trail", skill: "Path Tracing", rounds: 10,
      card: "Help FocusBee reach the flower!", icon: "honeycomb_cluster", pose: "bee_singing",
      text: "Follow the correct path and help FocusBee reach the flower!", example: ["hex_gold", "hex_gold", "hex_gold", "flower_pink"], result: "Nice Work!" },
    { id: "spotTheDifference", mode: "hard", title: "Spot the Difference", skill: "Visual Comparison", rounds: 5,
      card: "Find what's different!", icon: "bee_surprised", pose: "bee_surprised",
      text: "Look at the two pictures. What's different?", example: ["flower_pinkStem", "flower_daisyStem"], result: "Well Done!" },
    { id: "queensPattern", mode: "hard", title: "Queen's Pattern", skill: "Pattern Memory", rounds: 5,
      card: "Remember the colour pattern!", icon: "bee_crown", pose: "bee_crown",
      text: "Remember the honeycomb colours, then repeat them in order!", example: ["hex_pink", "hex_blue", "hex_green"], result: "Pattern Master!" },
  ];
  const game = (id) => GAMES.find((g) => g.id === id);
  const mode = (id) => MODES.find((m) => m.id === id);
  const gamesFor = (modeId) => GAMES.filter((g) => g.mode === modeId);

  // ---------- Scoring (approved Q2, Q3, Q6) ----------
  const POINTS = 20;
  function stars(correct, total) {
    const r = total ? correct / total : 0;
    return r >= 0.9 ? 3 : r >= 0.6 ? 2 : 1;
  }

  // ---------- Safe local storage ----------
  const store = {
    get(key, fallback) {
      try { const v = localStorage.getItem(key); return v === null ? fallback : JSON.parse(v); } catch (e) { return fallback; }
    },
    set(key, value) { try { localStorage.setItem(key, JSON.stringify(value)); } catch (e) { /* private mode: keep in memory only */ } },
  };

  // ---------- Progress ----------
  const blank = () => ({ records: {}, completedModes: [], celebratedModes: [], hasSeenHowToPlay: false });
  const Progress = {
    data: Object.assign(blank(), store.get("fb.progress", {})),
    save() { store.set("fb.progress", this.data); },
    isCompleted(m) { return this.data.completedModes.includes(m); },
    // Exhibition mode (Settings) opens every mode so booth visitors can try any game.
    isUnlocked(m) { return m === "easy" || Settings.exhibition || (m === "medium" ? this.isCompleted("easy") : this.isCompleted("medium")); },
    record(id) { return this.data.records[id] || null; },
    get currentMode() { return (MODES.find((m) => this.isUnlocked(m.id) && !this.isCompleted(m.id)) || MODES[2]).id; },
    markHowToPlaySeen() { this.data.hasSeenHowToPlay = true; this.save(); },
    saveResult(r) {
      const prev = this.data.records[r.game];
      const rec = prev ? { ...prev } : { bestStars: 0, bestPoints: 0, bestCorrect: 0, total: r.total, bestSeconds: r.seconds, timesPlayed: 0 };
      const isNewBest = !prev || r.points > rec.bestPoints;
      rec.bestStars = Math.max(rec.bestStars, r.stars);
      rec.bestPoints = Math.max(rec.bestPoints, r.points);
      rec.bestCorrect = Math.max(rec.bestCorrect, r.correct);
      rec.bestSeconds = prev ? Math.min(rec.bestSeconds, r.seconds) : r.seconds;
      rec.total = r.total; rec.timesPlayed += 1;
      this.data.records[r.game] = rec;
      let newlyCompleted = null;
      const m = game(r.game).mode;
      if (gamesFor(m).every((g) => this.data.records[g.id]) && !this.isCompleted(m)) {
        this.data.completedModes.push(m); newlyCompleted = m;
      }
      this.save();
      return { isNewBest, newlyCompleted };
    },
    needsCelebration(m) { return this.isCompleted(m) && !this.data.celebratedModes.includes(m); },
    markCelebrated(m) { if (!this.data.celebratedModes.includes(m)) { this.data.celebratedModes.push(m); this.save(); } },
    nextGame(id) {
      const g = game(id);
      const unplayed = gamesFor(g.mode).find((x) => x.id !== id && !this.record(x.id));
      if (unplayed) return unplayed.id;
      const i = GAMES.indexOf(g);
      const following = GAMES[i + 1];
      return following && this.isUnlocked(following.mode) ? following.id : null;
    },
    reset() { this.data = blank(); this.save(); },
  };

  // ---------- Settings + sound ----------
  const Settings = {
    effects: store.get("fb.effects", true),
    music: store.get("fb.music", true),
    exhibition: store.get("fb.exhibition", false),
    setExhibition(v) { this.exhibition = v; store.set("fb.exhibition", v); },
    setEffects(v) { this.effects = v; store.set("fb.effects", v); },
    setMusic(v) { this.music = v; store.set("fb.music", v); Sound.updateMusic(); },
  };

  const Sound = {
    clips: {},
    music: null,
    unlocked: false,
    load() {
      ["tap", "correct", "try_again", "win", "level_complete"].forEach((n) => {
        const a = new Audio("assets/sounds/" + n + ".mp3"); a.preload = "auto"; this.clips[n] = a;
      });
    },
    play(name) {
      if (!Settings.effects) return;
      const a = this.clips[name]; if (!a) return;
      try { a.currentTime = 0; const p = a.play(); if (p && p.catch) p.catch(() => {}); } catch (e) {}
    },
    // Browsers only allow sound after the first tap, so music starts then.
    unlock() { if (this.unlocked) return; this.unlocked = true; this.updateMusic(); },
    updateMusic() {
      if (!this.unlocked) return;
      if (Settings.music && !document.hidden) {
        if (!this.music) { this.music = new Audio("assets/sounds/music.mp3"); this.music.loop = true; this.music.volume = 0.35; }
        const p = this.music.play(); if (p && p.catch) p.catch(() => {});
      } else if (this.music) { this.music.pause(); }
    },
  };

  const Haptics = {
    correct() { Sound.play("correct"); if (navigator.vibrate) navigator.vibrate(30); },
    tryAgain() { Sound.play("try_again"); if (navigator.vibrate) navigator.vibrate([15, 40, 15]); },
    tap() { Sound.play("tap"); },
  };

  // ---------- Game session (same flow as GameSession.swift) ----------
  class GameSession {
    constructor(gameId, total) { this.game = gameId; this.total = total || game(gameId).rounds; this.onChange = () => {}; this.reset(); }
    reset() {
      this.round = 0; this.correct = 0; this.points = 0; this.missed = false; this.feedback = null;
      this.paused = false; this.confirmExit = false; this.result = null; this.acc = 0; this.since = Date.now();
    }
    get finished() { return !!this.result; }
    get canInteract() { return !this.feedback && !this.paused && !this.confirmExit && !this.finished; }
    get progress() { return (this.finished ? this.total : this.round) / this.total; }
    get displayRound() { return Math.min(this.round + 1, this.total); }
    elapsed() { return Math.max(0, Math.floor((this.acc + (this.since ? Date.now() - this.since : 0)) / 1000)); }
    answer(correct) {
      if (!this.canInteract) return;
      if (correct) { if (!this.missed) { this.correct++; this.points += POINTS; } this.feedback = "correct"; }
      else { this.missed = true; this.feedback = "tryAgain"; }
      this.onChange();
    }
    dismissFeedback() {
      const shown = this.feedback; if (!shown) return;
      this.feedback = null;
      if (shown === "correct") {
        if (this.round + 1 < this.total) { this.round++; this.missed = false; } else { this.finish(); }
      }
      this.onChange();
    }
    pause() { if (this.paused || this.finished) return; if (this.since) { this.acc += Date.now() - this.since; this.since = null; } this.paused = true; this.onChange(); }
    resume() { if (!this.paused) return; this.paused = false; this.confirmExit = false; this.since = Date.now(); this.onChange(); }
    finish() {
      const seconds = this.elapsed(); this.acc = seconds * 1000; this.since = null;
      this.result = { game: this.game, correct: this.correct, total: this.total, seconds, points: this.points, stars: stars(this.correct, this.total) };
    }
  }

  // ---------- Router ----------
  // The screens live in a simple stack. One extra browser-history entry acts
  // as a "trap", so the phone's back gesture goes back one screen instead of
  // leaving the site (it only leaves from the Start screen).
  const Router = {
    stack: [],
    render: () => {},
    push(route) { this.stack.push(route); this.render(); },
    replace(routes) { this.stack = routes.slice(); this.render(); },
    pop() { if (this.stack.length) { this.stack.pop(); this.render(); } },
    popToRoot() { this.stack = []; this.render(); },
    popTo(name, arg) {
      const i = this.stack.map((r) => r.name + ":" + (r.arg || "")).lastIndexOf(name + ":" + (arg || ""));
      if (i >= 0) { this.stack = this.stack.slice(0, i + 1); this.render(); } else this.push({ name, arg });
    },
    showInstruction(g) { this.replace([{ name: "selectMode" }, { name: "gameSelection", arg: game(g).mode }, { name: "instruction", arg: g }]); },
    showLevelComplete(m) { this.replace([{ name: "selectMode" }, { name: "levelComplete", arg: m }]); },
    showJourney() { this.replace([{ name: "selectMode" }, { name: "journey" }]); },
    get current() { return this.stack[this.stack.length - 1] || { name: "start" }; },
    armBackTrap() { try { history.pushState({ fb: "trap" }, ""); } catch (e) {} },
  };
  window.addEventListener("popstate", () => {
    if (Router.stack.length) {
      if (Router.onBack) Router.onBack(); else Router.pop();
      Router.armBackTrap();
    }
  });

  // ---------- Helpers ----------
  const rand = (n) => Math.floor(Math.random() * n);
  const pick = (arr) => arr[rand(arr.length)];
  const shuffle = (arr) => { const a = arr.slice(); for (let i = a.length - 1; i > 0; i--) { const j = rand(i + 1); [a[i], a[j]] = [a[j], a[i]]; } return a; };
  const fmtTime = (s) => String(Math.floor(s / 60)).padStart(2, "0") + ":" + String(s % 60).padStart(2, "0");

  window.FB = { MODES, GAMES, game, mode, gamesFor, POINTS, stars, Progress, Settings, Sound, Haptics, GameSession, Router, rand, pick, shuffle, fmtTime };
})();
