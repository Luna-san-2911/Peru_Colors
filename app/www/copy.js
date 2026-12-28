document.addEventListener("click", async function(event) {
  const button = event.target.closest("[data-copy-target]");
  if (!button) return;
  const target = document.getElementById(button.dataset.copyTarget);
  if (!target) return;
  if (!button.dataset.originalLabel) {
    button.dataset.originalLabel = button.textContent;
  }
  const original = button.dataset.originalLabel;
  if (button._copyTimer) {
    clearTimeout(button._copyTimer);
    button._copyTimer = null;
  }
  const status = document.getElementById("copy_status");
  const scheduleReset = () => {
    button._copyTimer = setTimeout(() => {
      button.textContent = original;
      if (status) status.textContent = "";
      button._copyTimer = null;
    }, 1600);
  };
  try {
    if (!navigator.clipboard || typeof navigator.clipboard.writeText !== "function") {
      throw new Error("Clipboard API unavailable");
    }
    await navigator.clipboard.writeText(target.textContent);
    button.textContent = "Copied";
    if (status) status.textContent = "Copied to clipboard.";
    scheduleReset();
  } catch (error) {
    const range = document.createRange();
    range.selectNodeContents(target);
    const selection = window.getSelection();
    if (selection) {
      selection.removeAllRanges();
      selection.addRange(range);
    }
    button.textContent = "Selected - copy manually";
    if (status) status.textContent = "Text selected; copy manually.";
    scheduleReset();
  }
});
