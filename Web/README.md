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

`iconButtonProps` and `createIconButton` require a meaningful accessible label and a known icon name. Available icons are `close`, `check`, `plus`, `search`, `refresh`, `chevron-left`, `chevron-right`, `chevron-down`, `logout`, `trash` and `download`. The SVG itself is decorative. `iconPaths`, `iconProps` and `createIcon` can render an icon beside visible text.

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

## List filters

Use native buttons with `aria-pressed` for filters that change the displayed results. The application supplies the group name, labels, selected state and event handlers. Keep native keyboard behavior. For navigation between pages or panels, retain the appropriate navigation or tab semantics.

```html
<div role="group" aria-label="Item filter">
  <button class="nui-button nui-filter-button" type="button" aria-pressed="true">All</button>
  <button class="nui-button nui-filter-button" type="button" aria-pressed="false">Unread</button>
</div>
```

`filterButtonProps` provides a native button type and a selected appearance linked to the required `pressed` boolean. It accepts the existing `size`, `disabled` and `className` options.

```tsx
import { filterButtonProps } from "./notelligent-ui.mjs";

<div role="group" aria-label="Item filter">
  <button {...filterButtonProps({ pressed: filter === "all" })} onClick={() => setFilter("all")}>All</button>
  <button {...filterButtonProps({ pressed: filter === "unread" })} onClick={() => setFilter("unread")}>Unread</button>
</div>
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

## Loading

Use `nui-spinner` on an empty span for an indeterminate loading indicator. It inherits the surrounding text color and scales with its font size. It remains visible without rotation when reduced motion is enabled, including in forced colors.

Choose a named progress indicator for a standalone spinner. For a spinner accompanying a visible label or an existing live region, hide the spinner from assistive technology to avoid announcing the same state twice.

```html
<span class="nui-spinner" role="progressbar" aria-label="Loading"></span>
<p class="nui-status" role="status" aria-atomic="true">
  <span class="nui-spinner" aria-hidden="true"></span> Loading items…
</p>
```

`spinnerProps` supports the same two modes and requires either a non-empty `label` or `decorative: true`. `applySpinner(span, options)` sets the class and accessibility attributes on an existing span.

```tsx
import { spinnerProps, statusProps } from "./notelligent-ui.mjs";

{loading && <span {...spinnerProps({ label: "Loading" })} />}
<p {...statusProps({ urgency: "polite" })}>
  {loading && <span {...spinnerProps({ decorative: true })} />}
  {loading ? "Loading items…" : "Items loaded."}
</p>
```

The application controls visibility, loading and completion messages, cancellation and retries. When a loading message already uses a live region, keep it and use a decorative spinner. A named spinner exposes indeterminate progress without an additional live announcement. Use localized labels and text, and remove or hide the spinner when loading ends.

## Sidebar navigation

The optional [SidebarLayout](Sidebar.tsx) adapter uses the host application's React and automatic JSX runtime. Copy it beside the module and declaration, and load the matching stylesheet. The base HTML and CSS controls do not require React.

```tsx
<SidebarLayout
  items={[{ id: "inbox", label: "Inbox" }, { id: "settings", label: "Settings" }]}
  current={page}
  onNavigate={setPage}
  navigationLabel="Main navigation"
  brand={<a className="nui-focus" href="/">Home</a>}
  accountName={displayName}
  accountAction={<button type="button" className="nui-button" onClick={signOut}>Sign out</button>}
  mainId="content"
  skipLabel="Skip to content"
>
  <main id="content" tabIndex={-1}>{view}</main>
</SidebarLayout>
```

Supply unique item IDs, visible labels and optional decorative icons. Set `current` after accepting navigation. The component marks the active button with `aria-current="page"`. The host controls routing, account actions and page content. The skip link targets the focusable main element. Tab moves through native controls, and Enter or Space activates a destination.

The sidebar stays at the top as the document scrolls. Avoid an extra scrolling or clipping ancestor around the layout. At short heights the sidebar scrolls independently to the account area. At 740 CSS pixels or less it becomes an in-flow header with a wrapping text grid. The optional `accountDetail` is hidden at this width. Supply an identifying `accountName` even when the account has no display name.

Quiet buttons use the same current-item styling for `aria-current="page"` in navigation and `aria-current="true"` in record lists. This leaves the focus outline available for keyboard navigation.

Verify navigation on a long page at the bottom, then at a short height, and at a narrow width. Check the skip link, keyboard access to the last action, visible focus, current page and text wrapping.

## Panels, floating surfaces and dialogs

Use `nui-panel` for a card. Spacing and surface color group the content without a visible border. Add `nui-panel--bordered` when the boundary needs emphasis. Both variants reserve the same space and show a border in increased contrast and forced colors. An explicit `--nui-surface-border` still sets the border color on all surfaces in its scope.

```html
<section class="nui-panel">…</section>
<section class="nui-panel nui-panel--bordered">…</section>
```

Use `nui-floating` for a floating surface, `nui-disclosure` on native `<details>`, and `nui-dialog`, `nui-dialog__header` and `nui-dialog__actions` for the shared dialog surface and action layout. Position floating content with your existing popover or positioning mechanism. A `popover` attribute on an HTML element uses the browser's native top layer. Existing React dialog/portal systems can use the same CSS classes while retaining their original focus and dismissal behavior.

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

Open [verify.html](verify.html) for native form, filter, field, status, spinner, contrast, icon and dialog focus checks. Open [example.html](example.html) to try the controls, Tab navigation, required input, popover, Escape cancellation, close and confirmation. Inspect light/dark and narrow/wide appearances, and increased text size. Enable reduced motion and rerun the checks to verify the static spinner. Check high contrast and forced colors where supported.
