# Apple platforms

NotelligentUI is a Swift package for native SwiftUI interfaces on iOS and iPadOS 16 or later and macOS 13 or later. It requires Swift tools 5.9 or later and has no third-party dependencies.

Add this package to your project at a specific revision or release version. In Xcode, add the `NotelligentUI` library product to your application target. You can also add a local copy of the package as a dependency to build without fetching it from the network.

## Primary actions

Apply `notelligentPrimaryAction()` to a button that performs the main action. It uses the standard prominent button style, a contrast-aware system blue resolved for iOS and iPadOS, and the native appearance and accent on macOS. The system draws the label, pressed, disabled and focus states. Keep the ordinary system style for secondary and destructive actions.

```swift
import NotelligentUI
import SwiftUI

struct PrimaryActionExample: View {
    @State private var saved: Bool = false

    var body: some View {
        VStack(spacing: 16) {
            Text(saved ? "Saved" : "Ready to save")
            Button("Save") { saved = true }
                .notelligentPrimaryAction()
                .disabled(saved)
        }
        .padding()
    }
}
```

On iOS and iPadOS, `NotelligentPrimaryAction.uiColor` provides the same resolved UIKit tint for a native control. The modifier already applies it to SwiftUI buttons. Avoid overriding the button foreground or tint from a surrounding view.

## Neutral colors

The five opaque neutral color tokens are `background`, `surface`, `selection`, `primaryText` and `secondaryText`. Use these on custom content surfaces. System controls should retain their platform semantic colors.

```swift
import NotelligentUI
import SwiftUI

struct NeutralColorExample: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Welcome")
                .foregroundStyle(NotelligentNeutralColor.primaryText.color)
            Text("Choose an item to continue.")
                .foregroundStyle(NotelligentNeutralColor.secondaryText.color)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(NotelligentNeutralColor.background.color)
    }
}
```

The `color` property adapts to the system appearance. Use `color(for:)` with an explicit `ColorScheme` when choosing the appearance of custom content yourself. On iOS use `uiColor`, and on macOS use `nsColor`, for similarly adaptive colors in native controls. The `lightRGB` and `darkRGB` properties expose the underlying 24-bit sRGB values. These neutral tokens are base colors. Keep the system's accessibility-specific colors and adjustments for controls and selection, and verify text contrast and recognizability of custom surfaces.
