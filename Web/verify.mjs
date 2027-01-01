import { applyButton, applyField, applyStatus, applySpinner, buttonProps, createButton, createIconButton, filterButtonProps, dialogProps, openDialog, closeDialog } from "./notelligent-ui.mjs";

const results = document.getElementById("results");
let passed = 0;
let total = 0;
function check(label, condition) {
  total += 1;
  if (condition) passed += 1;
  const item = document.createElement("li");
  item.dataset.pass = String(Boolean(condition));
  item.textContent = `${condition ? "PASS" : "FAIL"} — ${label}`;
  results.append(item);
}

function luminance(rgb) {
  const components = rgb.match(/\d+(?:\.\d+)?/g).slice(0, 3).map((value) => {
    const channel = Number(value) / 255;
    return channel <= 0.04045 ? channel / 12.92 : ((channel + 0.055) / 1.055) ** 2.4;
  });
  return 0.2126 * components[0] + 0.7152 * components[1] + 0.0722 * components[2];
}

function contrast(a, b) {
  const first = luminance(a);
  const second = luminance(b);
  return (Math.max(first, second) + 0.05) / (Math.min(first, second) + 0.05);
}

function colorFor(element, property) {
  const probe = document.createElement("span");
  probe.style.color = `var(${property})`;
  element.append(probe);
  const color = getComputedStyle(probe).color;
  probe.remove();
  return color;
}

const tokens = ["background", "surface", "selection", "primary-text", "secondary-text"];
const expected = {
  light: ["rgb(250, 250, 250)", "rgb(241, 241, 241)", "rgb(231, 231, 231)", "rgb(23, 23, 23)", "rgb(98, 98, 98)"],
  dark: ["rgb(18, 18, 18)", "rgb(27, 27, 27)", "rgb(39, 39, 39)", "rgb(242, 242, 242)", "rgb(165, 165, 165)"]
};
const explicitScheme = CSS.supports("color", "light-dark(black, white)");
const systemScheme = matchMedia("(prefers-color-scheme: dark)").matches ? "dark" : "light";
const strongBoundaries = matchMedia("(prefers-contrast: more), (forced-colors: active)").matches;
for (const scheme of ["light", "dark"]) {
  const fixture = document.getElementById(scheme);
  const colors = tokens.map((token) => colorFor(fixture, `--nui-${token}`));
  const effectiveScheme = explicitScheme ? scheme : systemScheme;
  check(`${scheme} fixture neutral palette`, colors.every((color, index) => color === expected[effectiveScheme][index]));
  check(`${scheme} fixture neutral text contrast`, colors.slice(0, 3).every((surface) => colors.slice(3).every((ink) => contrast(surface, ink) >= 4.5)));
  const primary = getComputedStyle(fixture.querySelector(".nui-button--primary"));
  check(`${scheme} fixture primary action contrast`, contrast(primary.color, primary.backgroundColor) >= 4.5);
  const input = fixture.querySelector("input");
  const inputStyle = getComputedStyle(input);
  check(`${scheme} fixture input boundary contrast`, contrast(inputStyle.backgroundColor, inputStyle.borderTopColor) >= 3);
  const current = createButton(document, "Current item", { variant: "quiet" });
  fixture.append(current);
  for (const value of ["page", "true"]) {
    current.setAttribute("aria-current", value);
    const style = getComputedStyle(current);
    check(`${scheme} current item (${value})`, strongBoundaries
      ? style.textDecorationLine.includes("underline")
      : style.backgroundColor === colors[2]);
  }
  current.remove();
  const card = getComputedStyle(fixture.querySelector(".nui-panel"));
  const outlined = getComputedStyle(fixture.querySelector(".nui-panel--bordered"));
  check(`${scheme} default card boundary`, card.borderTopColor === (strongBoundaries ? outlined.borderTopColor : "rgba(0, 0, 0, 0)"));
  check(`${scheme} visible optional border`, outlined.borderTopStyle === "solid" && outlined.borderTopWidth === "1px" && outlined.borderTopColor !== "rgba(0, 0, 0, 0)");
  check(`${scheme} stable card spacing`, card.borderTopWidth === outlined.borderTopWidth && card.padding === outlined.padding);
  for (const surface of ["nui-dialog", "nui-floating"]) {
    const probe = document.createElement("div");
    probe.className = surface;
    fixture.append(probe);
    check(`${scheme} ${surface} keeps its border`, getComputedStyle(probe).borderTop === outlined.borderTop);
    probe.remove();
  }
}

const custom = document.getElementById("custom");
const customizedButton = getComputedStyle(custom.querySelector(".nui-button--primary"));
check("host action and foreground overrides", customizedButton.backgroundColor === "rgb(23, 92, 80)" && customizedButton.color === "rgb(255, 255, 255)");
check("host surface and text overrides", getComputedStyle(custom).backgroundColor === "rgb(255, 255, 255)" && getComputedStyle(custom).color === "rgb(0, 0, 0)");

const disabled = document.getElementById("disabled");
let activated = false;
disabled.addEventListener("click", () => { activated = true; });
disabled.click();
check("native disabled action cannot activate", !activated && disabled.disabled);
check("hidden control remains hidden", getComputedStyle(document.getElementById("hidden")).display === "none");
const input = document.querySelector("#light input");
const invalidEmpty = !input.checkValidity();
input.value = "Example";
check("required input retains native validity", invalidEmpty && input.checkValidity());
input.value = "";

const host = document.getElementById("host");
function hostStyles() {
  return [host, ...host.querySelectorAll("button, input")].map((element) => {
    const style = getComputedStyle(element);
    return [style.color, style.backgroundColor, style.fontFamily, style.border, style.padding, style.display];
  });
}
const library = document.getElementById("library");
const withLibrary = JSON.stringify(hostStyles());
library.disabled = true;
const withoutLibrary = JSON.stringify(hostStyles());
library.disabled = false;
check("unmodified host styles", withLibrary === withoutLibrary);
const form = document.createElement("form");
const submitCounter = { value: 0 };
form.addEventListener("submit", (event) => { event.preventDefault(); submitCounter.value++; });
const implicit = createButton(document, "No submit", { type: undefined });
form.append(implicit);
document.body.append(form);
implicit.click();
check("undefined new button type cannot submit its form", implicit.type === "button" && submitCounter.value === 0);
const explicit = createButton(document, "Submit", { type: "submit" });
form.append(explicit);
explicit.click();
check("explicit submit keeps native form activation", submitCounter.value === 1);
form.remove();

const native = document.createElement("button");
native.className = "host-control nui-button--primary";
native.type = "reset";
native.disabled = true;
applyButton(native, { variant: "destructive" });
check("applyButton preserves native type, disabled state and host class", native.type === "reset" && native.disabled && native.classList.contains("host-control") && native.classList.contains("nui-button--destructive") && !native.classList.contains("nui-button--primary"));
check("button props default to a safe type", buttonProps().type === "button");
const iconButton = createIconButton(document, { icon: "close", label: "Close dialog" });
const icon = iconButton.querySelector("svg");
check("icon button has a name and decorative native SVG", iconButton.getAttribute("aria-label") === "Close dialog" && icon.getAttribute("aria-hidden") === "true" && icon.getAttribute("stroke-width") === "2");

for (const [name, accessibleLabel] of [["logout", "Sign out"], ["trash", "Delete"], ["download", "Download"]]) {
  const button = createIconButton(document, { icon: name, label: accessibleLabel });
  const image = button.querySelector("svg");
  check(`${name} icon has a name and decorative SVG paths`, button.getAttribute("aria-label") === accessibleLabel && image.getAttribute("aria-hidden") === "true" && image.querySelectorAll("path[d]").length > 0);
  custom.append(button);
}

for (const scheme of ["light", "dark"]) {
  const fixture = document.getElementById(scheme);
  const group = document.createElement("div");
  group.setAttribute("role", "group");
  group.setAttribute("aria-label", "Item filter");
  const filters = ["All", "Unread"];
  const buttons = filters.map((label) => createButton(document, label));
  function updateFilter(selected) {
    buttons.forEach((button, index) => {
      const props = filterButtonProps({ pressed: index === selected });
      button.className = props.className;
      button.type = props.type;
      button.setAttribute("aria-pressed", String(props["aria-pressed"]));
    });
  }
  buttons.forEach((button, index) => {
    button.addEventListener("click", () => updateFilter(index));
    group.append(button);
  });
  fixture.append(group);
  updateFilter(0);
  const selectedStyle = getComputedStyle(buttons[0]);
  const idleStyle = getComputedStyle(buttons[1]);
  check(`${scheme} pressed filter has distinct, readable styling`, selectedStyle.backgroundColor !== idleStyle.backgroundColor && contrast(selectedStyle.color, selectedStyle.backgroundColor) >= 4.5);
  buttons[1].focus();
  buttons[1].click();
  check(`${scheme} filter stays a focused native button when selection changes`, buttons[0].getAttribute("aria-pressed") === "false" && buttons[1].getAttribute("aria-pressed") === "true" && buttons[1].type === "button" && document.activeElement === buttons[1]);
}

const container = document.createElement("div");
const label = document.createElement("label");
const fieldControl = document.createElement("input");
const description = document.createElement("p");
const errorText = document.createElement("p");
container.append(label, fieldControl, description, errorText);
document.body.append(container);
applyField({ container, label, control: fieldControl, description, error: errorText }, { id: "verification-title", description: true, error: true, required: true });
check("field associates label, hint and error with its native control", label.control === fieldControl && fieldControl.getAttribute("aria-describedby") === `${description.id} ${errorText.id}` && fieldControl.getAttribute("aria-invalid") === "true" && !fieldControl.checkValidity());
fieldControl.value = "Corrected";
applyField({ container, label, control: fieldControl, description, error: errorText }, { id: "verification-title", description: true, invalid: false });
check("corrected field removes error reference and retains native validity", fieldControl.getAttribute("aria-describedby") === description.id && fieldControl.getAttribute("aria-invalid") === "false" && fieldControl.required && fieldControl.checkValidity());
container.remove();

const status = document.createElement("p");
applyStatus(status, { tone: "error", urgency: "assertive" });
const assertive = status.getAttribute("role") === "alert" && status.classList.contains("nui-tone--error");
applyStatus(status, { tone: "success", urgency: "polite" });
check("status updates semantics and visual tone without accumulating classes", assertive && status.getAttribute("role") === "status" && status.classList.contains("nui-tone--success") && !status.classList.contains("nui-tone--error"));

for (const scheme of ["light", "dark"]) {
  const fixture = document.getElementById(scheme);
  for (const tone of ["success", "warning", "error"]) {
    applyStatus(status, { tone });
    fixture.append(status);
    const style = getComputedStyle(status);
    check(`${scheme} ${tone} status contrast`, contrast(style.color, style.backgroundColor) >= 4.5);
  }
}
status.remove();

const reduceMotion = matchMedia("(prefers-reduced-motion: reduce)").matches;
const forcedColors = matchMedia("(forced-colors: active)").matches;
for (const scheme of ["light", "dark"]) {
  const fixture = document.getElementById(scheme);
  const spinner = applySpinner(document.createElement("span"), { label: "Loading" });
  fixture.append(spinner);
  const style = getComputedStyle(spinner);
  check(`${scheme} spinner exposes named indeterminate progress`, spinner.getAttribute("role") === "progressbar" && spinner.getAttribute("aria-label") === "Loading" && !spinner.hasAttribute("aria-valuenow") && !spinner.hasAttribute("aria-hidden"));
  check(`${scheme} spinner inherits color and has a visible ring`, style.borderTopColor === style.color && Number.parseFloat(style.borderTopWidth) > 0 && Number.parseFloat(style.width) > 0 && style.borderTopStyle === "solid" && contrast(style.borderTopColor, getComputedStyle(fixture).backgroundColor) >= 3);
  check(`${scheme} spinner respects reduced motion (${reduceMotion})`, style.animationName === (reduceMotion ? "none" : "nui-spin"));
  check(`${scheme} spinner ring retains a visible gap (forced colors: ${forcedColors})`, forcedColors ? style.borderInlineEndStyle === "none" : style.borderInlineEndColor === "rgba(0, 0, 0, 0)");
  spinner.hidden = true;
  check(`${scheme} completed loading can hide its spinner`, getComputedStyle(spinner).display === "none");
  spinner.hidden = false;

  const loading = applyStatus(document.createElement("p"), { urgency: "polite" });
  applySpinner(spinner, { decorative: true });
  loading.append(spinner, " Loading items…");
  fixture.append(loading);
  check(`${scheme} adjacent status retains the only live message`, loading.getAttribute("role") === "status" && spinner.getAttribute("aria-hidden") === "true" && !spinner.hasAttribute("role") && !spinner.hasAttribute("aria-label") && !spinner.hasAttribute("aria-live"));
}

const modalArea = document.createElement("section");
modalArea.className = "verification-modal-area";
const trigger = createButton(document, "Open");
const other = document.createElement("input");
const second = createButton(document, "Second trigger");
const dialog = document.createElement("dialog");
const props = dialogProps({ label: "Focus verification" });
dialog.className = props.className;
dialog.setAttribute("aria-label", props["aria-label"]);
const initial = createButton(document, "Initial focus");
dialog.append(initial);
modalArea.append(trigger, other, second, dialog);
document.body.append(modalArea);
const closeEvent = () => new Promise(resolve => dialog.addEventListener("close", resolve, { once: true }));
const tick = () => new Promise(resolve => setTimeout(resolve, 0));

trigger.focus();
const opened = openDialog(dialog, { trigger, initialFocus: initial });
check("native modal opens, sets initial focus and does not reopen an open dialog", opened && dialog.open && document.activeElement === initial && !openDialog(dialog));
let closed = closeEvent();
closeDialog(dialog, "done");
await closed;
check("closing the modal restores the initiating control and native return value", !dialog.open && document.activeElement === trigger && dialog.returnValue === "done");

openDialog(dialog, { trigger, initialFocus: initial });
check("a reopened modal starts with an empty native return value", dialog.returnValue === "");
closed = closeEvent();
closeDialog(dialog);
other.focus();
await closed;
check("a later valid focus target is not overridden on close and cancellation keeps an empty value", document.activeElement === other && dialog.returnValue === "");

trigger.focus();
openDialog(dialog, { trigger, initialFocus: initial });
trigger.remove();
closed = closeEvent();
closeDialog(dialog);
other.focus();
await closed;
check("a removed trigger is never restored", !trigger.isConnected && document.activeElement === other);

second.focus();
openDialog(dialog, { trigger: second, initialFocus: initial });
closed = closeEvent();
closeDialog(dialog);
openDialog(dialog, { trigger: second, initialFocus: initial });
await closed;
await tick();
check("an earlier close event cannot restore focus out of a reopened modal", dialog.open && document.activeElement === initial);
closed = closeEvent();
closeDialog(dialog);
await closed;
check("closing the reopened modal restores its origin once", !dialog.open && document.activeElement === second);
// Failed native opens must not erase a dialog's previous value.
const detached = document.createElement("dialog");
detached.returnValue = "prior";
let failedOpen = false;
try { openDialog(detached); } catch { failedOpen = true; }
check("a failed native open retains its prior return value", failedOpen && detached.returnValue === "prior");
modalArea.remove();
window.scrollTo(0, 0);

document.getElementById("summary").textContent = `${passed} of ${total} checks passed`;
