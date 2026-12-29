#if os(macOS)
  import AppKit
  import XCTest
  @testable import NotelligentUI

  final class AppKitFloatingSurfaceTests: XCTestCase {
    @MainActor
    func testAccessibilityChangesUseOneOpaqueSurfaceAndRestoreMaterial() async throws {
      _ = NSApplication.shared
      let notifications: NotificationCenter = NotificationCenter()
      var options: FloatingSurfaceAccessibility = FloatingSurfaceAccessibility(
        reduceTransparency: false, increaseContrast: false)
      let content: NSView = NSView()
      let surface: NotelligentFloatingSurfaceView = NotelligentFloatingSurfaceView(
        contentView: content, cornerRadius: 12, opaqueColor: .surface,
        notifications: notifications, accessibility: { options })
      let host: NSView = NSView(frame: NSRect(x: 0, y: 0, width: 320, height: 150))
      host.appearance = NSAppearance(named: .aqua)
      surface.frame = host.bounds
      host.addSubview(surface)
      host.layoutSubtreeIfNeeded()
      XCTAssertIdentical(surface.contentView, content)
      XCTAssertEqual(surface.subviews.count, 2)
      XCTAssertIdentical(surface.subviews.first, surface.materialView)
      XCTAssertIdentical(surface.subviews.last, content)
      XCTAssertEqual(surface.layer?.cornerRadius, 12)
      XCTAssertEqual(content.frame, surface.bounds)
      XCTAssertFalse(surface.materialView.isHidden)
      XCTAssertEqual(surface.layer?.backgroundColor?.alpha, 0)
      XCTAssertEqual(surface.layer?.borderWidth, 0)

      options = FloatingSurfaceAccessibility(reduceTransparency: true, increaseContrast: false)
      notifications.post(
        name: NSWorkspace.accessibilityDisplayOptionsDidChangeNotification, object: nil)
      await waitForChange { surface.materialView.isHidden }
      XCTAssertEqual(surface.layer?.borderWidth, 0)
      try assertColor(surface.layer?.backgroundColor, rgb: NotelligentNeutralColor.surface.lightRGB)

      // A new parent appearance must resolve the layer color again.
      host.appearance = NSAppearance(named: .darkAqua)
      try assertColor(surface.layer?.backgroundColor, rgb: NotelligentNeutralColor.surface.darkRGB)
      options = FloatingSurfaceAccessibility(reduceTransparency: false, increaseContrast: true)
      notifications.post(
        name: NSWorkspace.accessibilityDisplayOptionsDidChangeNotification, object: nil)
      await waitForChange { surface.layer?.borderWidth == 1 }
      XCTAssertTrue(surface.materialView.isHidden)
      try assertColor(surface.layer?.borderColor, rgb: 0xFFFFFF)
      host.appearance = NSAppearance(named: .aqua)
      try assertColor(surface.layer?.backgroundColor, rgb: NotelligentNeutralColor.surface.lightRGB)
      try assertColor(surface.layer?.borderColor, rgb: 0x000000)

      options = FloatingSurfaceAccessibility(reduceTransparency: false, increaseContrast: false)
      notifications.post(
        name: NSWorkspace.accessibilityDisplayOptionsDidChangeNotification, object: nil)
      await waitForChange { !surface.materialView.isHidden }
      XCTAssertEqual(surface.layer?.borderWidth, 0)
      XCTAssertEqual(surface.layer?.backgroundColor?.alpha, 0)
      XCTAssertEqual(surface.subviews.count, 2)
      XCTAssertFalse(content.isHidden)
    }

    @MainActor
    func testLegacyMaterialAndCurrentMaterialSelection() async throws {
      let legacy: NSVisualEffectView = try XCTUnwrap(
        NotelligentFloatingSurfaceView.makeMaterial(cornerRadius: 12, allowsGlass: false)
          as? NSVisualEffectView)
      XCTAssertEqual(legacy.material, .popover)
      XCTAssertEqual(legacy.blendingMode, .behindWindow)
      XCTAssertEqual(legacy.state, .followsWindowActiveState)
      let automatic: NSView = NotelligentFloatingSurfaceView.makeMaterial(cornerRadius: 14)
      #if compiler(>=6.2)
        if #available(macOS 26, *) {
          let glass: NSGlassEffectView = try XCTUnwrap(automatic as? NSGlassEffectView)
          XCTAssertEqual(glass.style, .regular)
          XCTAssertEqual(glass.cornerRadius, 14)
          return
        }
      #endif
      XCTAssertTrue(automatic is NSVisualEffectView)
    }

    @MainActor
    func testOpaqueRenderingAndContentHitTestingInHiddenWindows() async throws {
      _ = NSApplication.shared
      for (name, appearance) in [("light", NSAppearance.Name.aqua), ("dark", .darkAqua)] {
        let window: NSWindow = NSWindow(
          contentRect: NSRect(x: 0, y: 0, width: 320, height: 140), styleMask: .borderless,
          backing: .buffered, defer: true)
        let content: NSView = NSView()
        let button: NSButton = NSButton(title: "Open details", target: nil, action: nil)
        button.bezelStyle = .rounded
        button.translatesAutoresizingMaskIntoConstraints = false
        let heading: NSTextField = NSTextField(labelWithString: "Example panel")
        heading.font = .systemFont(ofSize: 16, weight: .semibold)
        heading.textColor = NotelligentNeutralColor.primaryText.nsColor
        heading.translatesAutoresizingMaskIntoConstraints = false
        content.addSubview(heading)
        content.addSubview(button)
        NSLayoutConstraint.activate([
          heading.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: 20),
          heading.topAnchor.constraint(equalTo: content.topAnchor, constant: 20),
          button.trailingAnchor.constraint(equalTo: content.trailingAnchor, constant: -20),
          button.bottomAnchor.constraint(equalTo: content.bottomAnchor, constant: -20),
        ])
        let surface: NotelligentFloatingSurfaceView = NotelligentFloatingSurfaceView(
          contentView: content, cornerRadius: 14, opaqueColor: .surface,
          notifications: NotificationCenter(),
          accessibility: {
            FloatingSurfaceAccessibility(reduceTransparency: false, increaseContrast: true)
          })
        window.appearance = NSAppearance(named: appearance)
        window.contentView = surface
        defer { window.contentView = nil }
        surface.layoutSubtreeIfNeeded()
        surface.displayIfNeeded()
        XCTAssertFalse(window.isVisible)
        XCTAssertFalse(window.isKeyWindow)
        XCTAssertFalse(window.isMainWindow)
        let buttonCenter: NSPoint = surface.convert(
          NSPoint(x: button.bounds.midX, y: button.bounds.midY), from: button)
        let hit: NSView? = surface.hitTest(surface.convert(buttonCenter, to: surface.superview))
        XCTAssertTrue(hit === button || hit?.isDescendant(of: button) == true)
        try assertColor(
          surface.layer?.backgroundColor,
          rgb: name == "light"
            ? NotelligentNeutralColor.surface.lightRGB : NotelligentNeutralColor.surface.darkRGB)
        try captureAppKitView(surface, name: "surface-\(name)-high-contrast")
      }
    }

    @MainActor private func waitForChange(_ condition: () -> Bool) async {
      for _ in 0..<20 {
        if condition() { return }
        await Task.yield()
      }
      XCTAssertTrue(condition())
    }

    private func assertColor(_ color: CGColor?, rgb: UInt32) throws {
      let value: NSColor = try XCTUnwrap(NSColor(cgColor: XCTUnwrap(color))?.usingColorSpace(.sRGB))
      XCTAssertEqual(value.redComponent, CGFloat((rgb >> 16) & 255) / 255, accuracy: 0.001)
      XCTAssertEqual(value.greenComponent, CGFloat((rgb >> 8) & 255) / 255, accuracy: 0.001)
      XCTAssertEqual(value.blueComponent, CGFloat(rgb & 255) / 255, accuracy: 0.001)
      XCTAssertEqual(value.alphaComponent, 1, accuracy: 0.001)
    }
  }
#endif
