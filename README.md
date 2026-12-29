# Notelligent UI

Reusable neutral colors and control styles for native Apple apps and the web. The library has no third-party dependencies.

## Apple platforms

Swift tools 5.9 or later, iOS and iPadOS 16 or later, and macOS 13 or later.

Use the `NotelligentUI` library product and pin the package to the release version in `Package.swift`.

```swift
.package(url: "https://github.com/ymuichiro/notelligent-ui.git", exact: "1.0.0")
```

```swift
import NotelligentUI
import SwiftUI

Button("Save") { save() }
    .notelligentPrimaryAction()

Text("Preferences")
    .foregroundStyle(NotelligentNeutralColor.primaryText.color)
```

See [Apple usage](Apple.md) for details. Run `swift test` on macOS to verify the package.

## Web

Check out the version you want to use.

```sh
git clone --branch 1.0.0 --depth 1 https://github.com/ymuichiro/notelligent-ui.git
```

Copy `Web/notelligent-ui.css` into your application's local assets and add the stylesheet to the page.

```html
<link rel="stylesheet" href="notelligent-ui.css" />
<button class="nui-button nui-button--primary" type="submit">Save</button>
```

See [Web usage](Web/README.md) for theme integration and verification. Open `Web/example.html` and `Web/verify.html` in a browser.
