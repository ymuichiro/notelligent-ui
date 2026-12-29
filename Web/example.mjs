import { applyField, applyStatus, badgeProps, createIconButton, openDialog, closeDialog } from "./notelligent-ui.mjs";

const form = document.getElementById("preferences");
const dialog = document.getElementById("review");
const notice = document.getElementById("notice");
const state = document.getElementById("state");
const field = {
  container: document.getElementById("title-field"),
  label: document.querySelector('[for="title"]'),
  control: document.getElementById("title"),
  description: document.getElementById("title-description"),
  error: document.getElementById("title-error"),
};

function updateField(invalid) {
  applyField(field, { id: "title", description: true, error: invalid, invalid, required: true });
  field.error.hidden = !invalid;
}

function setState(saved) {
  state.className = badgeProps({ tone: saved ? "success" : "neutral" }).className;
  state.textContent = saved ? "Applied" : "Unsaved";
  notice.hidden = !saved;
  if (saved) {
    applyStatus(notice, { tone: "success" });
    notice.textContent = "Preferences applied.";
  }
}

const close = createIconButton(document, { icon: "close", label: "Close dialog", variant: "quiet" });
close.addEventListener("click", () => closeDialog(dialog, "cancel"));
document.getElementById("review-header").append(close);
updateField(false);

form.addEventListener("input", () => {
  if (field.control.value.trim()) updateField(false);
  setState(false);
});
form.addEventListener("reset", () => { updateField(false); setState(false); });
form.addEventListener("submit", (event) => {
  event.preventDefault();
  if (!field.control.value.trim()) {
    updateField(true);
    field.control.focus();
    return;
  }
  openDialog(dialog, { trigger: event.submitter, initialFocus: document.getElementById("cancel") });
});
dialog.addEventListener("close", () => {
  if (dialog.returnValue === "apply") setState(true);
});
