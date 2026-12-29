# Web

Copy `notelligent-ui.css` from a fixed release into your project's local assets. Serve it with the rest of the application.

```html
<link rel="stylesheet" href="notelligent-ui.css" />
<button class="nui-button nui-button--primary" type="submit">Save</button>
<button class="nui-button" type="button">Cancel</button>
<label>
  Title
  <input class="nui-input" required />
</label>
```

The stylesheet adds no script, font, network request or build dependency. Apply classes only to the elements you want to style. The classes keep native semantics and keyboard behavior. Use `disabled` on disabled form controls. If you use `aria-disabled`, handle activation in your application. Use `nui-input` on text inputs, text areas and selects, and keep the native styles for checkboxes, radio buttons, sliders and other specialized inputs. Use `nui-focus` to give another keyboard-operable element the same focus indicator.

## Colors and themes

The five neutral custom properties adapt to the document's `color-scheme`. The optional `nui-theme` class applies the background and primary text colors to a surface without changing the scheme, fonts or layout. Use `nui-muted` for secondary text. In browsers supporting `light-dark()`, an explicitly selected light or dark scheme is respected. Older browsers use the system preference. Declare `color-scheme: light dark` on a standalone page to support both appearances. Keep your own theme settings when integrating the controls into an existing page.

Override any of `--nui-background`, `--nui-surface`, `--nui-selection`, `--nui-primary-text` and `--nui-secondary-text` in your stylesheet or on a themed ancestor. The primary action is neutral by default. Define the filled action and foreground pair together with its interaction colors to use a custom accent.

```css
.example-theme {
  --nui-action: #175c50;
  --nui-on-action: #ffffff;
  --nui-action-hover: #10473d;
  --nui-action-active: #0c382f;
}
```

Set `--nui-focus-color` or `--nui-input-border` if your theme needs a different accessible boundary color. Check customized foreground and background pairs in every supported appearance and interaction state. Aim for 4.5:1 contrast for normal text and 3:1 for necessary control boundaries and focus indicators.

## Verification

Open [example.html](example.html) in a browser. Use Tab and Shift+Tab, edit the fields, select an option, submit a valid value or reset the form, and check the disabled action. Inspect the page in light and dark appearances, at narrow and wide viewport sizes and increased browser text size. Check high contrast and forced colors where supported.

Open [verify.html](verify.html) in the same browser to run checks for the neutral palette, text contrast, host-theme overrides, control visibility and native form validity. It reports the results on the page. Both pages use only files in this directory.
