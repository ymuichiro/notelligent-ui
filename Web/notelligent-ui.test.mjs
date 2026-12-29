import assert from "node:assert/strict";
import test from "node:test";
import { buttonProps, createButton, iconButtonProps, iconPaths, fieldProps, inputProps, statusProps, dialogProps } from "./notelligent-ui.mjs";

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

test("icon buttons require an explicit label and a known icon", () => {
  assert.equal(iconButtonProps({ icon: "close", label: " Close " })["aria-label"], "Close");
  assert.throws(() => iconButtonProps({ icon: "close", label: " " }), TypeError);
  assert.throws(() => iconPaths("constructor"), TypeError);
  assert.throws(() => iconPaths("unknown"), TypeError);
  const paths = iconPaths("check");
  paths.length = 0;
  assert.ok(iconPaths("check").length > 0);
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

test("dialog properties specify exactly one accessible name", () => {
  assert.equal(dialogProps({ labelledBy: "title", describedBy: "hint more" })["aria-describedby"], "hint more");
  assert.equal(dialogProps({ label: "Confirm" })["aria-label"], "Confirm");
  assert.throws(() => dialogProps({}), TypeError);
  assert.throws(() => dialogProps({ label: "Name", labelledBy: "title" }), TypeError);
});
