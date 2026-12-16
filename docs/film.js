const film = document.querySelector("video");
const start = document.querySelector(".start");
const chapters = document.querySelector(".chapters");
const buttons = [...chapters.querySelectorAll("button")];
const errorMessage = document.querySelector("#error");

function markChapter() {
  const active = buttons.filter(button => Number(button.dataset.time) <= film.currentTime).pop();
  for (const button of buttons) {
    if (button === active && !film.ended) button.setAttribute("aria-current", "true");
    else button.removeAttribute("aria-current");
  }
}

function showError() {
  errorMessage.hidden = false;
  start.hidden = true;
  film.controls = true;
}

function playFrom(seconds) {
  start.hidden = true;
  film.controls = true;
  errorMessage.hidden = true;
  if (film.error) film.load();
  // Setting currentTime before metadata arrives sets the initial playback position.
  film.currentTime = seconds;
  const playback = film.play();
  film.focus({ preventScroll: true });
  if (playback) playback.catch(error => {
    if (error.name === "NotAllowedError" || error.name === "AbortError") return;
    showError();
  });
  const rect = film.getBoundingClientRect();
  if (rect.top < 0 || rect.bottom > window.innerHeight) {
    film.scrollIntoView({ block: "center" });
  }
}

start.addEventListener("click", () => playFrom(0));
for (const button of buttons) {
  button.addEventListener("click", () => playFrom(Number(button.dataset.time)));
}
film.addEventListener("error", showError);
film.addEventListener("timeupdate", markChapter);
film.addEventListener("playing", () => {
  errorMessage.hidden = true;
  start.hidden = true;
  film.controls = true;
  markChapter();
});
film.addEventListener("ended", () => {
  markChapter();
  if (!document.fullscreenElement && !film.webkitDisplayingFullscreen) {
    film.controls = false;
    start.hidden = false;
    film.load();
  }
});

if (!film.error) {
  film.controls = false;
  start.hidden = false;
  chapters.hidden = false;
} else {
  showError();
}
