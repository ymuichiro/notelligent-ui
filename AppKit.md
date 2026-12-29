# AppKit components

These components are available on macOS 13 or later. All creation, presentation, and view updates happen on the main actor. They are designed for native AppKit interfaces with no third-party dependencies.

## Modal panel

`NotelligentModalPanel` supplies a title, an arbitrary native view, and a right-aligned pair of system buttons. The confirmation button is the default action and Return invokes it. Escape cancels. Confirmation first asks the focused editor to finish editing, so a field that rejects the edit can keep the panel open.

Create and present the panel from an appropriate user action. The caller controls application activation and carries out the operation only after receiving the native `.OK` response. Closing the panel cancels its own modal session.

```swift
import AppKit
import NotelligentUI

@MainActor
func editedValue(_ initialValue: String) -> String? {
  let field = NSTextField(string: initialValue)
  field.setAccessibilityLabel("Name")
  let panel = NotelligentModalPanel(
    title: "Edit name",
    content: field,
    confirmTitle: "Save",
    cancelTitle: "Cancel"
  )
  return panel.runModal(initialFocus: field) == .OK ? field.stringValue : nil
}
```

Supply a body with a meaningful intrinsic height or layout constraints. `preferredWidth` sets the requested width and expands as needed to fit the action labels. A body with substantial content can provide its own scroll view. The caller retains responsibility for validation, saving, cancellation of unsaved work, and destructive actions. For a simple message or a destructive confirmation, use a native `NSAlert` with the appropriate button roles.

## Floating surface view

`NotelligentFloatingSurfaceView` supplies a single rounded material behind arbitrary native content. Use it as the content of a custom transparent floating window or panel. Native `NSPopover` already provides its own material and can retain its standard appearance.

On macOS 26 and later, when building with an SDK that declares the glass effect API, the view uses regular liquid glass. On earlier systems or older toolchains it uses `NSVisualEffectView` with the native popover material. Reduce Transparency and Increase Contrast produce an opaque neutral surface. Increase Contrast also adds a clearly visible light or dark outline. Changes to the effective appearance and accessibility options are handled automatically.

```swift
import AppKit
import NotelligentUI

@MainActor
func makeFloatingContent() -> NotelligentFloatingSurfaceView {
  let content = NSView()
  let label = NSTextField(labelWithString: "Available")
  label.translatesAutoresizingMaskIntoConstraints = false
  content.addSubview(label)
  NSLayoutConstraint.activate([
    label.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: 12),
    label.trailingAnchor.constraint(equalTo: content.trailingAnchor, constant: -12),
    label.topAnchor.constraint(equalTo: content.topAnchor, constant: 12)
  ])
  return NotelligentFloatingSurfaceView(contentView: content, cornerRadius: 12)
}
```

The view sizes its material and content to its enclosing bounds. Choose the panel's size, position, activation, and dismissal behavior in the caller. `opaqueColor` optionally selects a different opaque neutral token for the accessibility fallback. Keep the window's background transparent when using this custom surface, and ensure that text and controls remain legible over the actual backdrop in both appearances. Avoid placing separate material layers behind the same content.
