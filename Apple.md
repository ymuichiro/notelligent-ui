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

The `color` property adapts to the system appearance. Use `color(for:)` with an explicit `ColorScheme` when choosing the appearance of custom content yourself. On iOS use `uiColor`, and on macOS use `nsColor`, for similarly adaptive native colors. The `lightRGB` and `darkRGB` properties expose the underlying 24-bit sRGB values. These APIs use the standard-contrast palette.

For custom content that responds to Increased Contrast, use the explicit contrast-aware API. `rgb(for:contrast:)` resolves the same 24-bit sRGB value for custom drawing or embedded content. Increased Contrast strengthens selection and makes secondary text the same color as primary text. Use system semantic colors on native controls.

```swift
struct ContrastExample: View {
    @Environment(\.colorScheme) private var scheme: ColorScheme
    @Environment(\.colorSchemeContrast) private var contrast: ColorSchemeContrast

    var body: some View {
        Text("Selected item")
            .foregroundStyle(NotelligentNeutralColor.secondaryText.color(for: scheme, contrast: contrast))
            .padding()
            .background(NotelligentNeutralColor.selection.color(for: scheme, contrast: contrast))
    }
}
```

## Buttons and icons

`NotelligentPrimaryButton` creates a native button and applies the same modifier as the primary action example. Its label can be any SwiftUI view. `NotelligentIconButton` requires an accessible name and accepts a system image or a custom icon. The default minimum label size is 44 points on iOS and iPadOS. macOS uses native sizing unless you provide `minimumSize`. Apply ordinary SwiftUI modifiers to configure the color, size or enabled state.

```swift
import NotelligentUI
import SwiftUI

struct ActionButtonsExample: View {
    @State private var saved: Bool = false

    var body: some View {
        HStack {
            NotelligentPrimaryButton(action: { saved = true }) {
                Label("Save", systemImage: "checkmark")
            }
            .disabled(saved)

            NotelligentIconButton(
                systemName: "xmark",
                accessibilityLabel: Text("Clear"),
                action: { saved = false })
        }
    }
}
```

## Icon menus

`NotelligentIconMenu` uses SwiftUI's native `Menu` with an icon and a required accessible name. Its minimum label sizing follows the same platform defaults as `NotelligentIconButton`. On macOS, native menu styles may constrain the requested label size and the system determines the control size. Supply menu content with a view builder and choose a system image or a custom icon view. Apply SwiftUI menu styles and other modifiers as needed for the surrounding controls.

```swift
NotelligentIconMenu(systemName: "ellipsis", accessibilityLabel: Text("Options")) {
    Button("Rename", action: rename)
    Button("Delete", role: .destructive, action: delete)
}

NotelligentIconMenu(accessibilityLabel: Text("Settings"), minimumSize: 44) {
    Button("Appearance", action: showAppearance)
} icon: {
    Image(systemName: "gearshape")
        .font(.title3)
}
```

## Confirmations

Use `notelligentConfirmation` for a standard alert with cancel and confirm actions. You control when the alert is presented and what the actions do. The confirming action supports the ordinary or destructive system role. All titles and the optional message accept `Text` so the app controls localization.

```swift
import NotelligentUI
import SwiftUI

struct ConfirmationExample: View {
    @State private var confirmingDeletion: Bool = false
    @State private var hasDraft: Bool = true

    var body: some View {
        Button("Delete draft", role: .destructive) { confirmingDeletion = true }
            .disabled(!hasDraft)
            .notelligentConfirmation(
                Text("Delete draft?"), isPresented: $confirmingDeletion,
                message: Text("The draft will be removed."),
                confirmTitle: Text("Delete"), confirmRole: .destructive,
                onConfirm: { hasDraft = false })
    }
}
```

## Floating surfaces and progress

Use `notelligentFloatingSurface(in:)` once around a group of custom floating controls. It uses regular Liquid Glass on iOS, iPadOS and macOS 26 with a supporting SDK. Earlier OS versions and compilers use regular material. Reduce Transparency, Increased Contrast or `prefersGlass: false` selects an opaque background. The default boundary is shown with Increased Contrast. Set `borderPolicy: .whenOpaque` to show a boundary on all opaque surfaces.

The shape, opaque background, boundary color and width can be configured. A translucent `glassScrim` helps contrast over changing content. Set it according to the app's background and verify readability in both appearances. Use `NotelligentFloatingSurface` directly for a decorative background behind a custom layout. It does not intercept input or add an accessibility element.

```swift
import NotelligentUI
import SwiftUI

struct FloatingControlsExample: View {
    @Environment(\.colorScheme) private var scheme: ColorScheme
    @State private var loading: Bool = false

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                NotelligentIconButton(
                    systemName: "arrow.clockwise",
                    accessibilityLabel: Text("Reload"),
                    action: { loading = true })
                NotelligentIconButton(
                    systemName: "xmark",
                    accessibilityLabel: Text("Cancel"),
                    action: { loading = false })
            }
            .buttonStyle(.plain)
            .padding(8)
            .notelligentFloatingSurface(
                in: Capsule(),
                glassScrim: scheme == .dark ? .black.opacity(0.35) : .clear)

            if loading {
                NotelligentProgressPanel("Loading")
            }
        }
    }
}
```

`NotelligentProgressPanel` supports a text label, a custom label or no label. It uses the native indeterminate progress indicator inside a floating surface. It does not manage the operation or block interaction. Standard sheets, popovers, menus and toolbars already have their own platform material. Use their system rendering for those surfaces.

## Bounded modals

`NotelligentModalSurface` provides a scrollable surface for a modal that needs explicit size and clearance constraints. It defaults to an opaque surface, a maximum width of 480 points and a maximum height of 700 points. Both the content and the action group scroll together. The heading receives accessibility focus when the surface appears, and the surface exposes modal accessibility traits. Use the platform alert for ordinary confirmations.

The caller owns presentation, action behavior and dismissal. Apply `notelligentModalOverlay(isPresented:content:)` to the underlying interactive area of a custom modal. While the Boolean is true, the modifier disables the base view, hides it from accessibility and removes it from hit testing. The overlay is presented above these modifiers and its controls remain interactive. Use ordinary system sheets and alerts for standard presentations. Supply outer clearance for any occupied window region, `contentPadding` for the content and `scrollAccessibilityIdentifier` for the scroll view if needed. You may supply your own background view. Give action labels sufficient interactive height and preserve their native roles and accessibility names. The dimming layer intercepts taps without dismissing the modal.

```swift
import NotelligentUI
import SwiftUI

struct BoundedModalExample: View {
    @State private var reviewing: Bool = false
    @State private var accepted: Bool = false

    var body: some View {
        VStack {
            Text(accepted ? "Accepted" : "Pending")
            Button("Review") { reviewing = true }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .notelligentModalOverlay(isPresented: reviewing) {
            NotelligentModalSurface(
                title: Text("Review changes"),
                clearance: EdgeInsets(top: 20, leading: 0, bottom: 0, trailing: 0),
                contentPadding: 24
            ) {
                Text("Check the proposed changes and decide whether to continue.")
                    .fixedSize(horizontal: false, vertical: true)
            } actions: {
                Button(role: .cancel, action: { reviewing = false }) {
                    Text("Cancel")
                        .frame(maxWidth: .infinity, minHeight: 44)
                }
                .buttonStyle(.bordered)
                .keyboardShortcut(.cancelAction)

                NotelligentPrimaryButton(action: {
                    accepted = true
                    reviewing = false
                }) {
                    Text("Confirm")
                        .frame(maxWidth: .infinity, minHeight: 44)
                }
            }
            .accessibilityAction(.escape) { reviewing = false }
        }
    }
}
```
