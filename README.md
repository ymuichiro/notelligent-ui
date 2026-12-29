# Notelligent UI

Native controls, adaptive surfaces, and accessible dialogs for Apple platforms and the web. No third-party runtime dependencies.

## Apple platforms

Use the `NotelligentUI` library product with Swift tools 5.9 or later on iOS and iPadOS 16 or later, or macOS 13 or later. Pin the package in `Package.swift`.

```swift
.package(url: "https://github.com/ymuichiro/notelligent-ui.git", exact: "1.2.0")
```

```swift
import NotelligentUI
import SwiftUI

NotelligentPrimaryButton(action: save) {
    Label("Save", systemImage: "checkmark")
}
.disabled(isSaving)
```

See [SwiftUI](Apple.md) for actions, progress, confirmations, and scrollable modals. See [AppKit](AppKit.md) for modal panels and floating surfaces. Use a single surface on a custom group of floating controls. System sheets and popovers already manage their own material.

Run `swift test` on macOS to verify the package.

## Web

Copy the files you use from a fixed release into your local assets.

```sh
git clone --branch 1.2.0 --depth 1 https://github.com/ymuichiro/notelligent-ui.git
```

```html
<link rel="stylesheet" href="notelligent-ui.css" />
<button type="button" id="save">Save</button>
<script type="module">
  import { applyButton } from "./notelligent-ui.mjs";
  applyButton(document.querySelector("#save"), { variant: "primary" });
</script>
```

The stylesheet also works with plain HTML. The optional ES module includes native controls, field associations, status messages, and dialog focus management. Keep `notelligent-ui.d.mts` beside the module for TypeScript.

See [Web usage and verification](Web/README.md) and [the example](Web/example.html).

## Release 1.2.0

SwiftUI adds icon-only menus, a modal overlay that disables interaction and accessibility on the underlying view, and higher-contrast colors for custom content. Web adds a loading indicator with reduced-motion support, filter button states, and icons for signing out, deleting, and downloading. Existing integrations can adopt these additions individually.

## Release 1.1.0

This release adds reusable components alongside the existing neutral colors, primary action modifier, and CSS classes. Existing 1.0 integrations can adopt individual components as needed.
