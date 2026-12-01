/* FocusBee web – starts the app and draws the current screen. */
(function () {
  "use strict";
  const app = document.getElementById("app");
  const { Router, Sound } = FB;

  function render() {
    // Leftover dialogs from the previous screen
    document.querySelectorAll(".overlay").forEach((o) => { if (!o.dataset.keep) o.remove(); });
    Router.onBack = null;
    const r = Router.current;
    let el;
    switch (r.name) {
      case "start":         el = Screens.start(); break;
      case "howToPlay":     el = Screens.howToPlay(r.arg); break;
      case "selectMode":    el = Screens.selectMode(); break;
      case "gameSelection": el = Screens.gameSelection(r.arg); break;
      case "instruction":   el = Screens.instruction(r.arg); break;
      case "gameplay":
        // A game keeps its state while How to Play is open on top of it.
        if (!r.view) r.view = Games.frame(r.arg, r);
        el = r.view;
        Router.onBack = () => r.view.pauseGame();
        break;
      case "levelComplete": el = Screens.levelComplete(r.arg); break;
      case "journey":       el = Screens.journey(false); break;
      case "progressMap":   el = Screens.journey(true); break;
      case "settings":      el = Screens.settings(); break;
      case "about":         el = Screens.about(); break;
      default:              el = Screens.start();
    }
    app.replaceChildren(el);
    if (r.name !== "gameplay") window.scrollTo(0, 0);
  }

  Router.render = render;
  Sound.load();
  try { history.replaceState({ fb: "root" }, ""); } catch (e) {}
  Router.armBackTrap();

  // Leaving the tab pauses the game and the music.
  document.addEventListener("visibilitychange", () => {
    Sound.updateMusic();
    const r = Router.current;
    if (document.hidden && r.name === "gameplay" && r.view) r.view.pauseGame();
  });
  document.addEventListener("pointerdown", () => Sound.unlock(), { once: true });

  render();
})();
