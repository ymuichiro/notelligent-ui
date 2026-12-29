import assert from "node:assert/strict";
import test from "node:test";
import { buttonProps, createButton, filterButtonProps, iconButtonProps, iconPaths, fieldProps, inputProps, statusProps, spinnerProps, applySpinner, dialogProps } from "./notelligent-ui.mjs";

test("button properties are explicit and reject invalid types and states", () => {
  assert.deepEqual(buttonProps(), { className: "nui-button", type: "button" });
  assert.deepEqual(buttonProps({ type: "submit", variant: "primary", size: "compact", disabled: true, className: "extra" }), {
    className: "nui-button nui-button--primary nui-button--compact extra", type: "submit", disabled: true,
  });
  assert.throws(() => buttonProps({ type: "unknown" }), TypeError);
  assert.throws(() => buttonProps({ variant: "invalid" }), TypeError);
  assert.throws(() => buttonProps({ size: "invalid" }), TypeError);
  assert.throws(() => buttonProps({ disabled: "false" }), TypeError);
});

test("a new button never inherits the browser's implicit submit type", () => {
  const document = { createElement: () => ({ localName: "button", type: "submit", disabled: false,
    classList: { remove() {}, add() {} } }) };
  assert.equal(createButton(document, "Close").type, "button");
  assert.equal(createButton(document, "Close", { type: undefined }).type, "button");
  assert.equal(createButton(document, "Save", { type: "submit" }).type, "submit");
});

test("filter buttons require an explicit pressed state and preserve safe native behavior", () => {
  assert.deepEqual(filterButtonProps({ pressed: true, size: "compact", disabled: true, className: "extra" }), {
    className: "nui-button nui-button--compact nui-filter-button extra", type: "button", disabled: true, "aria-pressed": true,
  });
  assert.deepEqual(filterButtonProps({ pressed: false }), {
    className: "nui-button nui-filter-button", type: "button", "aria-pressed": false,
  });
  assert.throws(() => filterButtonProps(), TypeError);
  assert.throws(() => filterButtonProps({}), TypeError);
  assert.throws(() => filterButtonProps({ pressed: "true" }), TypeError);
  assert.throws(() => filterButtonProps({ pressed: true, disabled: "false" }), TypeError);
});

test("icon buttons require an explicit label and a known icon", () => {
  assert.equal(iconButtonProps({ icon: "close", label: " Close " })["aria-label"], "Close");
  assert.throws(() => iconButtonProps({ icon: "close", label: " " }), TypeError);
  assert.throws(() => iconPaths("constructor"), TypeError);
  assert.throws(() => iconPaths("unknown"), TypeError);
  const paths = iconPaths("check");
  paths.length = 0;
  assert.ok(iconPaths("check").length > 0);
  for (const name of ["logout", "trash", "download"]) {
    assert.ok(iconPaths(name).length > 0);
    assert.equal(iconButtonProps({ icon: name, label: name })["aria-label"], name);
  }
});

test("field properties link labels, description and errors without duplicating ID references", () => {
  const field = fieldProps({ id: "title", description: true, error: true, required: true, describedBy: "hint title-description" });
  assert.equal(field.label.htmlFor, field.control.id);
  assert.equal(field.control["aria-describedby"], "hint title-description title-error");
  assert.equal(field.error.id, "title-error");
  assert.equal(field.control["aria-invalid"], true);
  assert.equal(field.control.required, true);
  assert.equal(fieldProps({ id: "title", description: true }).control["aria-describedby"], "title-description");
  assert.equal(fieldProps({ id: "title" }).error, undefined);
  assert.throws(() => fieldProps({ id: "invalid id" }), TypeError);
  assert.throws(() => inputProps({ required: "true" }), TypeError);
});

test("status semantics are chosen independently of their visual tone", () => {
  assert.deepEqual(statusProps({ tone: "error" }), { className: "nui-status nui-tone--error", role: "status", "aria-atomic": true });
  assert.equal(statusProps({ tone: "warning", urgency: "assertive" }).role, "alert");
  assert.equal(statusProps({ urgency: "off" }).role, undefined);
  assert.throws(() => statusProps({ urgency: "invalid" }), TypeError);
});

test("a loading spinner is either named indeterminate progress or decorative", () => {
  assert.deepEqual(spinnerProps({ label: " Loading ", className: "extra" }), {
    className: "nui-spinner extra", role: "progressbar", "aria-label": "Loading",
  });
  assert.deepEqual(spinnerProps({ decorative: true }), { className: "nui-spinner", "aria-hidden": true });
  assert.throws(() => spinnerProps(), TypeError);
  assert.throws(() => spinnerProps({}), TypeError);
  assert.throws(() => spinnerProps({ label: " " }), TypeError);
  assert.throws(() => spinnerProps({ label: true }), TypeError);
  assert.throws(() => spinnerProps({ decorative: true, label: "Loading" }), TypeError);
  assert.throws(() => spinnerProps({ decorative: false }), TypeError);
  assert.throws(() => spinnerProps({ decorative: "true" }), TypeError);
});

test("applying a spinner preserves host classes and replaces its accessibility attributes", () => {
  const attributes = new Map();
  const classes = new Set(["host-class"]);
  const element = {
    localName: "span",
    classList: { add(...values) { values.forEach(value => classes.add(value)); }, remove() {} },
    setAttribute(name, value) { attributes.set(name, value); },
    removeAttribute(name) { attributes.delete(name); },
  };
  assert.equal(applySpinner(element, { label: "Saving" }), element);
  assert.deepEqual(Object.fromEntries(attributes), { role: "progressbar", "aria-label": "Saving" });
  applySpinner(element, { decorative: true });
  assert.deepEqual(Object.fromEntries(attributes), { "aria-hidden": "true" });
  applySpinner(element, { label: "Loading" });
  assert.deepEqual(Object.fromEntries(attributes), { role: "progressbar", "aria-label": "Loading" });
  assert.deepEqual([...classes], ["host-class", "nui-spinner"]);
  assert.throws(() => applySpinner({ localName: "button" }, { decorative: true }), TypeError);
});

test("dialog properties specify exactly one accessible name", () => {
  assert.equal(dialogProps({ labelledBy: "title", describedBy: "hint more" })["aria-describedby"], "hint more");
  assert.equal(dialogProps({ label: "Confirm" })["aria-label"], "Confirm");
  assert.throws(() => dialogProps({}), TypeError);
  assert.throws(() => dialogProps({ label: "Name", labelledBy: "title" }), TypeError);
});
