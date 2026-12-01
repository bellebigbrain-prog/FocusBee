/* FocusBee web – shared building blocks (same look as the iOS components). */
(function () {
  "use strict";

  // h("div", {class: "x", onclick: fn}, child, "text", …)
  function h(tag, attrs, ...children) {
    const el = document.createElement(tag);
    for (const [k, v] of Object.entries(attrs || {})) {
      if (v === null || v === undefined || v === false) continue;
      if (k === "style" && typeof v === "object") Object.assign(el.style, v);
      else if (k.startsWith("on")) el.addEventListener(k.slice(2), v);
      else if (k === "html") el.innerHTML = v;
      else el.setAttribute(k, v === true ? "" : v);
    }
    for (const c of children.flat()) {
      if (c === null || c === undefined || c === false) continue;
      el.appendChild(typeof c === "string" || typeof c === "number" ? document.createTextNode(String(c)) : c);
    }
    return el;
  }

  const ICONS = {
    back: '<path d="M19 12H5M11 5l-7 7 7 7"/>',
    pause: '<rect x="6" y="5" width="4" height="14" rx="1.2" fill="currentColor" stroke="none"/><rect x="14" y="5" width="4" height="14" rx="1.2" fill="currentColor" stroke="none"/>',
    close: '<path d="M6 6l12 12M18 6L6 18"/>',
    home: '<path d="M4 11l8-7 8 7v9h-5v-6H9v6H4z" fill="currentColor" stroke="none"/>',
    gear: '<circle cx="12" cy="12" r="3"/><path stroke-width="2" d="M19.4 15a1.65 1.65 0 0 0 .33 1.82l.06.06a2 2 0 1 1-2.83 2.83l-.06-.06a1.65 1.65 0 0 0-1.82-.33 1.65 1.65 0 0 0-1 1.51V21a2 2 0 1 1-4 0v-.09A1.65 1.65 0 0 0 9 19.4a1.65 1.65 0 0 0-1.82.33l-.06.06a2 2 0 1 1-2.83-2.83l.06-.06a1.65 1.65 0 0 0 .33-1.82 1.65 1.65 0 0 0-1.51-1H3a2 2 0 1 1 0-4h.09A1.65 1.65 0 0 0 4.6 9a1.65 1.65 0 0 0-.33-1.82l-.06-.06a2 2 0 1 1 2.83-2.83l.06.06a1.65 1.65 0 0 0 1.82.33H9a1.65 1.65 0 0 0 1-1.51V3a2 2 0 1 1 4 0v.09a1.65 1.65 0 0 0 1 1.51 1.65 1.65 0 0 0 1.82-.33l.06-.06a2 2 0 1 1 2.83 2.83l-.06.06a1.65 1.65 0 0 0-.33 1.82V9a1.65 1.65 0 0 0 1.51 1H21a2 2 0 1 1 0 4h-.09a1.65 1.65 0 0 0-1.51 1z"/>',
    play: '<path d="M7 4.5v15l12-7.5z" fill="currentColor" stroke="none"/>',
    restart: '<path d="M4 4v6h6"/><path d="M5.5 15a7.5 7.5 0 1 0 1.8-7.8L4 10"/>',
    question: '<circle cx="12" cy="12" r="9.5"/><path d="M9.3 9.3a2.8 2.8 0 1 1 3.9 2.6c-.8.4-1.2 1-1.2 1.9V14"/><circle cx="12" cy="17.3" r=".9" fill="currentColor"/>',
    lock: '<rect x="5" y="10.5" width="14" height="10" rx="2" fill="currentColor" stroke="none"/><path d="M8 10.5V7.5a4 4 0 0 1 8 0v3"/>',
    unlock: '<rect x="5" y="10.5" width="14" height="10" rx="2" fill="currentColor" stroke="none"/><path d="M8 10.5V7.5a4 4 0 0 1 7.6-1.7"/>',
    check: '<path d="M5 12.5l4.5 4.5L19 7"/>',
    clock: '<circle cx="12" cy="12" r="9" fill="currentColor" stroke="none"/><path d="M12 7v5l3 2" stroke="#fff"/>',
    undo: '<path d="M9 14L4 9l5-5"/><path d="M4 9h10.5a5.5 5.5 0 0 1 0 11H11"/>',
    speaker: '<path d="M4 9.5h3.5L12 5.5v13l-4.5-4H4z" fill="currentColor" stroke="none"/><path d="M15.5 9a4 4 0 0 1 0 6M18 6.5a7.5 7.5 0 0 1 0 11"/>',
    music: '<path d="M9 18V5.5l10-2V16"/><circle cx="6.5" cy="18" r="2.5" fill="currentColor"/><circle cx="16.5" cy="16" r="2.5" fill="currentColor"/>',
    map: '<path d="M3 6l6-2 6 2 6-2v14l-6 2-6-2-6 2z"/><path d="M9 4v14M15 6v14"/>',
    info: '<circle cx="12" cy="12" r="9.5"/><path d="M12 11v6"/><circle cx="12" cy="7.6" r=".9" fill="currentColor"/>',
    target: '<circle cx="12" cy="12" r="9"/><circle cx="12" cy="12" r="5"/><circle cx="12" cy="12" r="1.6" fill="currentColor"/>',
    timer: '<circle cx="12" cy="13" r="8"/><path d="M12 9v4l2.5 2M9.5 2.5h5"/>',
  };
  function icon(name, color) {
    const s = document.createElementNS("http://www.w3.org/2000/svg", "svg");
    s.setAttribute("viewBox", "0 0 24 24"); s.setAttribute("width", "22"); s.setAttribute("height", "22"); s.setAttribute("fill", "none"); s.setAttribute("stroke", "currentColor");
    s.setAttribute("stroke-width", "2.6"); s.setAttribute("stroke-linecap", "round"); s.setAttribute("stroke-linejoin", "round");
    s.setAttribute("aria-hidden", "true"); s.innerHTML = ICONS[name] || ""; if (color) s.style.color = color;
    return s;
  }

  // Belle's artwork – never stretched (object-fit: contain everywhere)
  function art(name, attrs) {
    return h("img", Object.assign({ src: "assets/art/" + name + ".png", alt: "", draggable: "false", class: "mascot" }, attrs || {}));
  }

  function button(label, onclick, kind, attrs) {
    return h("button", Object.assign({ class: "btn " + (kind || ""), onclick: (e) => { FB.Sound.unlock(); onclick(e); } }, attrs || {}), label);
  }
  function iconButton(name, label, onclick) {
    return h("button", { class: "icon-btn", "aria-label": label, onclick: () => { FB.Sound.unlock(); onclick(); } }, icon(name));
  }

  function header(title, iconName, onclick, right) {
    return h("div", { class: "header" },
      iconName ? h("div", { class: "left" }, iconButton(iconName, iconName === "home" ? "Home" : "Back", onclick)) : null,
      title ? h("h1", { class: "title" }, title) : null,
      right ? h("div", { class: "right" }, right) : null);
  }

  function ribbon(text, colour, width) {
    const w = width || 280;
    return h("div", { class: "ribbon " + (colour || "yellow"), style: { width: w + "px", maxWidth: "88vw" }, role: "heading", "aria-level": "1" },
      art("ribbon_" + (colour || "yellow"), { style: { width: "100%" } }),
      h("span", { style: { fontSize: Math.round(Math.min(w * 0.105, (w * 0.66) / (text.length * 0.52))) + "px" } }, text));
  }

  function mascot(pose, size, bob) {
    return art(pose, { class: "mascot" + (bob ? " bob" : ""), style: { width: size + "px", height: size + "px" } });
  }

  function bubble(text, tail) {
    return h("div", { class: "bubble tail-" + (tail || "left") }, text);
  }

  function starRow(n, size, arched, animate) {
    const row = h("div", { class: "stars" + (arched ? " arched" : ""), role: "img", "aria-label": n + " out of 3 stars" });
    for (let i = 0; i < 3; i++) {
      const on = i < n;
      const img = art("shape_star", { class: (on ? "" : "off") + (on && animate ? " pop" : ""), style: { width: size + "px", height: size + "px", animationDelay: (0.25 + i * 0.3) + "s" } });
      row.appendChild(img);
    }
    return row;
  }

  function footer() {
    return h("div", { class: "footer", "aria-hidden": "true" },
      art("bush_whiteFlowers", { class: "l1" }), art("grass_tuft1", { class: "l2" }),
      art("flower_daisyStem", { class: "r2" }), art("bush_pinkFlowers", { class: "r1" }));
  }

  // ---------- Overlays ----------
  function overlay(card, onBackdrop) {
    const o = h("div", { class: "overlay", role: "dialog", "aria-modal": "true" }, card);
    if (onBackdrop) o.addEventListener("click", (e) => { if (e.target === o) onBackdrop(); });
    return o;
  }

  // S1 Correct Feedback / S2 Try Again
  function feedbackOverlay(kind, onDismiss) {
    const correct = kind === "correct";
    let done = false;
    const close = () => { if (!done) { done = true; onDismiss(); } };
    const card = h("div", { class: "card" },
      h("div", { style: { position: "relative", display: "grid", placeItems: "center" } },
        correct ? art("burst", { style: { position: "absolute", width: "210px", top: "-26px" } }) : null,
        mascot(correct ? "bee_cheering" : "bee_confused", 150)),
      h("div", { style: { marginTop: "-22px" } }, ribbon(correct ? "Correct!" : "Try Again!", correct ? "green" : "pink", 250)),
      h("div", { class: "body", style: { fontSize: "19px", textAlign: "center" } }, correct ? "Amazing! You found it!" : "Almost there! Look carefully!"),
      correct ? null : button("Try again", close));
    const o = overlay(card, correct ? close : null);
    if (correct) setTimeout(close, 1300);
    return o;
  }

  // S3 Pause Menu
  function pauseOverlay({ onResume, onRestart, onHowToPlay, onExit }) {
    const withIcon = (name, label) => [icon(name), label];
    return overlay(h("div", { class: "card", style: { gap: "14px" } },
      h("div", { class: "header", style: { marginBottom: 0 } }, h("h2", { class: "title" }, "Pause"),
        h("div", { class: "right" }, iconButton("close", "Close and resume", onResume))),
      button(withIcon("play", "Resume"), onResume, "full"),
      button(withIcon("restart", "Restart"), onRestart, "secondary full"),
      button(withIcon("question", "How to Play"), onHowToPlay, "secondary full"),
      button(withIcon("close", "Exit"), onExit, "secondary full")));
  }

  // S7 Exit Confirmation (also reused for "Reset progress?")
  function confirmOverlay({ pose, title, text, small, onNo, onYes }) {
    return overlay(h("div", { class: "card", style: { background: "var(--white)", paddingTop: "70px", position: "relative", marginTop: "60px" } },
      h("div", { style: { position: "absolute", top: "-72px" } }, mascot(pose || "bee_crown", 130)),
      h("h2", { class: "title" }, title),
      h("div", { class: "body", style: { textAlign: "center", fontSize: "19px" } }, text),
      small ? h("div", { class: "caption" }, small) : null,
      h("div", { class: "row" }, button("No", onNo, "secondary"), button("Yes", onYes))));
  }

  window.UI = { h, icon, art, button, iconButton, header, ribbon, mascot, bubble, starRow, footer, overlay, feedbackOverlay, pauseOverlay, confirmOverlay };
})();
