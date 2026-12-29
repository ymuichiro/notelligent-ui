# Web

Copy `notelligent-ui.css` from a fixed release into your local application assets. The styles are opt-in. No network requests, fonts, framework dependencies or build steps are required. The HTML and CSS usage from 1.0 remains supported.

```html
<link rel="stylesheet" href="notelligent-ui.css" />
<button class="nui-button nui-button--primary" type="submit">Save</button>
<button class="nui-button nui-button--secondary" type="button">Cancel</button>
<label>
  Title
  <input class="nui-input" required />
</label>
```

Use native elements and native `disabled` for disabled form controls. If you use `aria-disabled`, handle activation in your application. Use `nui-input` on text inputs, text areas and selects. Keep the native appearance and behavior for checkboxes, radio buttons, sliders, file pickers and other specialized inputs. Use `nui-focus` for other keyboard-operable elements.

## Control properties and native elements

For JavaScript or TypeScript applications, also copy `notelligent-ui.mjs` and its adjacent type declaration `notelligent-ui.d.mts`. Import the module from local assets. The properties use standard HTML/React attribute names and can be used without creating or replacing an element. The DOM helpers use native elements without a framework. Application code owns event handlers, validation, loading state and submission.

```js
import { createButton, createIconButton, applyButton } from "./notelligent-ui.mjs";

const save = createButton(document, "Save", { variant: "primary", type: "submit" });
const refresh = createIconButton(document, { icon: "refresh", label: "Refresh", variant: "quiet" });
refresh.addEventListener("click", () => refreshItems());
form.append(save, refresh);
applyButton(save, { variant: "primary", disabled: true });
```

`buttonProps` and `createButton` default to `type="button"`. Use `submit` or `reset` explicitly for form actions. `applyButton` preserves the existing native button type and disabled state when those options are omitted, and replaces previously applied library button variant/size classes while retaining other classes. Variants are `default`, `primary`, `secondary`, `quiet` and `destructive`. Sizes are `default`, `compact` and `large`.

`iconButtonProps` and `createIconButton` require a meaningful accessible label and a known icon name. Available icons are `close`, `check`, `plus`, `search`, `refresh`, `chevron-left`, `chevron-right` and `chevron-down`. The SVG itself is decorative. `iconPaths`, `iconProps` and `createIcon` can render an icon beside visible text.

For React, spread the same typed properties into a native component. Pass the children, handlers and refs normally. The library has no React import.

```tsx
import { buttonProps, iconButtonProps, iconProps, iconPaths } from "./notelligent-ui.mjs";

<button {...buttonProps({ variant: "primary", type: "submit", disabled: saving })}>
  Save
</button>
<button {...iconButtonProps({ icon: "refresh", label: "Refresh", variant: "quiet" })} onClick={refreshItems}>
  <svg {...iconProps()}>{iconPaths("refresh").map((d) => <path key={d} d={d} />)}</svg>
</button>
```

## Fields and statuses

`inputProps` provides the native control class and optional ID, required/disabled state, `aria-invalid` and `aria-describedby`. `fieldProps` additionally returns linked label, description and error properties. A unique control ID is required. Include `description: true` or `error: true` only when the corresponding element is present. An error marks the control invalid. Additional descriptive IDs can be passed as a space-separated `describedBy` string.

```tsx
const title = fieldProps({ id: "title", required: true, description: true, error: Boolean(error) });

<div {...title.container}>
  <label {...title.label}>Title</label>
  <input {...title.control} value={value} onChange={onChange} />
  <p {...title.description}>A short title for the document.</p>
  {error && <p {...title.error}>{error}</p>}
</div>
```

For existing HTML, use `applyField({ container, label, control, description, error }, options)`. It sets the existing label association, control ID, `aria-describedby` and `aria-invalid`, and attaches the classes. It preserves unspecified required and disabled values. Supply all additional descriptive IDs in `describedBy`, because the helper sets the complete attribute. The application controls the `hidden` state of description and error elements and any changes to input values.

`statusProps` and `applyStatus` support `neutral`, `success`, `warning` and `error` tones with a separate urgency of `polite` (the default), `assertive` or `off`. Use `badgeProps` for a short visual status label. Include text that communicates the state and use assertive announcements only when needed. The application owns the message text and its lifetime.

```js
applyStatus(message, { tone: "error", urgency: "polite" });
message.textContent = "Could not save. Try again.";
```

## Panels, floating surfaces and dialogs

Use `nui-panel` for a bordered section, `nui-floating` for a floating surface, `nui-disclosure` on native `<details>`, and `nui-dialog`, `nui-dialog__header` and `nui-dialog__actions` for the shared dialog surface and action layout. Position floating content with your existing popover or positioning mechanism. A `popover` attribute on an HTML element uses the browser's native top layer. Existing React dialog/portal systems can use the same CSS classes while retaining their original focus and dismissal behavior.

Use a native `<dialog>` with `dialogProps` for accessible naming and `openDialog`/`closeDialog` to handle focus safely. The application decides when to open and close, which operation is confirmed, and whether a cancel event should prevent dismissal. An explicit `initialFocus` is optional. The native browser focus behavior is retained. A connected, visible, enabled trigger can regain focus at closure. A later user focus target is respected. Repeated opening of an already-open dialog is ignored. Each new opening clears the previous return value; closing can set a native `returnValue`. The actual open/close helpers return `true` when an operation is performed and `false` for a no-op.

```html
<dialog id="review" class="nui-dialog" aria-labelledby="review-title">
  <h2 id="review-title">Review changes</h2>
  <p>Apply the current settings?</p>
  <form method="dialog" class="nui-dialog__actions">
    <button class="nui-button nui-button--secondary" value="cancel">Cancel</button>
    <button class="nui-button nui-button--primary" value="apply">Apply</button>
  </form>
</dialog>
```

```js
import { openDialog } from "./notelligent-ui.mjs";
trigger.addEventListener("click", () => openDialog(dialog, { trigger }));
dialog.addEventListener("close", () => {
  if (dialog.returnValue === "apply") applySettings();
});
```

No script or style is injected by the JavaScript API. Load it as a locally served ES module under your existing content security policy. Static HTML may use the stylesheet directly.

## Colors and themes

Five neutral custom properties adapt to the document's `color-scheme`. The optional `nui-theme` class sets background and primary text. Use `nui-muted` for secondary text. Explicit light or dark schemes work in browsers supporting `light-dark()`; older browsers use the system preference. Declare `color-scheme: light dark` for a standalone page. Keep your own theme settings when integrating the controls.

Override `--nui-background`, `--nui-surface`, `--nui-selection`, `--nui-primary-text`, `--nui-secondary-text` or the semantic `--nui-success-text`, `--nui-warning-text` and `--nui-danger-text` in your stylesheet or on a themed ancestor. Define accent foreground/background and their interaction colors together.

```css
.example-theme {
  --nui-action: #175c50;
  --nui-on-action: #ffffff;
  --nui-action-hover: #10473d;
  --nui-action-active: #0c382f;
}
```

`--nui-focus-color`, `--nui-input-border`, `--nui-surface-border` and `--nui-backdrop` can be customized. Check custom foreground/background pairs across appearances and interactions. Aim for 4.5:1 contrast for normal text and 3:1 for necessary control boundaries and focus indicators.

## Verification

Run the JavaScript tests from this directory with Node.js 22 or later. If TypeScript is available in your development environment, type-check the API examples.

```sh
node --test notelligent-ui.test.mjs
tsc --strict --noEmit --module nodenext --moduleResolution nodenext --target es2022 --lib es2022,dom types.test.mts
```

Serve this directory locally to load ES modules in the browser. For example, with Python installed, run this command and open the resulting local URL.

```sh
python3 -m http.server 8000 --bind 127.0.0.1
```

Open [verify.html](verify.html) for native form, field, status, contrast, icon and dialog focus checks. Open [example.html](example.html) to try the controls, Tab navigation, required input, popover, Escape cancellation, close and confirmation. Inspect light/dark and narrow/wide appearances, and increased text size. Check high contrast and forced colors where supported.
