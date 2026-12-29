#if os(macOS)
  import AppKit
  import XCTest
  @testable import NotelligentUI

  final class AppKitModalTests: XCTestCase {
    @MainActor
    func testNativeResponseAndInvalidEditorStayLocal() async throws {
      let application: NSApplication = .shared
      let originalModal: NSWindow? = application.modalWindow
      let editor: ValidationView = ValidationView(frame: NSRect(x: 0, y: 0, width: 180, height: 35))
      let panel: NotelligentModalPanel = NotelligentModalPanel(
        title: "Edit value", content: editor, confirmTitle: "Save", cancelTitle: "Cancel")
      defer { panel.close() }

      XCTAssertIdentical(panel.defaultButtonCell, panel.confirmationButton.cell)
      XCTAssertEqual(panel.confirmationButton.keyEquivalent, "\r")
      XCTAssertEqual(panel.cancellationButton.keyEquivalent, "\u{1b}")
      XCTAssertIdentical(panel.confirmationButton.target, panel)
      XCTAssertIdentical(panel.cancellationButton.target, panel)
      XCTAssertTrue(panel.makeFirstResponder(editor))
      editor.permitsResignation = false
      XCTAssertNil(panel.response(for: .confirm))
      XCTAssertIdentical(panel.firstResponder, editor)
      XCTAssertEqual(panel.response(for: .cancel), .cancel)
      XCTAssertIdentical(panel.firstResponder, editor)
      editor.permitsResignation = true
      XCTAssertEqual(panel.response(for: .confirm), .OK)

      // An action invoked on an undisplayed panel must never stop another modal loop.
      panel.cancelOperation(nil)
      XCTAssertIdentical(application.modalWindow, originalModal)
      XCTAssertFalse(panel.isVisible)
      XCTAssertFalse(panel.isKeyWindow)
      XCTAssertFalse(panel.isMainWindow)
    }

    @MainActor
    func testLayoutFitsBodyAndLongLocalizedActionsInBothAppearances() async throws {
      _ = NSApplication.shared
      for (name, appearance) in [("light", NSAppearance.Name.aqua), ("dark", .darkAqua)] {
        let field: NSTextField = NSTextField(string: "Example value")
        field.setAccessibilityLabel("Value")
        let description: NSTextField = NSTextField(wrappingLabelWithString: "Choose a new value.")
        let body: NSStackView = NSStackView(views: [description, field])
        body.orientation = .vertical
        body.alignment = .leading
        body.spacing = 12
        let panel: NotelligentModalPanel = NotelligentModalPanel(
          title: "Review the proposed change", content: body,
          confirmTitle: "Confirm the selected changes", cancelTitle: "Return without saving",
          preferredWidth: 260)
        defer { panel.close() }
        panel.appearance = NSAppearance(named: appearance)
        let host: NSView = try XCTUnwrap(panel.contentView)
        host.layoutSubtreeIfNeeded()
        host.displayIfNeeded()
        let cancelRect: NSRect = host.convert(
          panel.cancellationButton.bounds, from: panel.cancellationButton)
        let confirmRect: NSRect = host.convert(
          panel.confirmationButton.bounds, from: panel.confirmationButton)
        let contentRect: NSRect = host.convert(body.bounds, from: body)
        XCTAssertGreaterThanOrEqual(
          cancelRect.width, panel.cancellationButton.fittingSize.width - 1)
        XCTAssertGreaterThanOrEqual(
          confirmRect.width, panel.confirmationButton.fittingSize.width - 1)
        XCTAssertLessThanOrEqual(cancelRect.maxX, confirmRect.minX)
        XCTAssertEqual(host.bounds.maxX - confirmRect.maxX, 24, accuracy: 1)
        XCTAssertTrue(host.bounds.insetBy(dx: -1, dy: -1).contains(confirmRect))
        XCTAssertTrue(host.bounds.insetBy(dx: -1, dy: -1).contains(contentRect))
        XCTAssertFalse(contentRect.intersects(confirmRect))
        XCTAssertFalse(panel.isVisible)
        XCTAssertFalse(panel.isKeyWindow)
        try captureAppKitView(host, name: "modal-\(name)")
      }
    }
  }

  @MainActor private final class ValidationView: NSView {
    var permitsResignation = true
    override var acceptsFirstResponder: Bool { true }
    override func resignFirstResponder() -> Bool { permitsResignation }
    override var intrinsicContentSize: NSSize { NSSize(width: 180, height: 35) }
  }

  @MainActor func captureAppKitView(_ view: NSView, name: String) throws {
    let bitmap: NSBitmapImageRep = try XCTUnwrap(
      view.bitmapImageRepForCachingDisplay(in: view.bounds))
    view.cacheDisplay(in: view.bounds, to: bitmap)
    let png: Data = try XCTUnwrap(bitmap.representation(using: .png, properties: [:]))
    XCTAssertGreaterThan(bitmap.pixelsWide, 0)
    XCTAssertGreaterThan(bitmap.pixelsHigh, 0)
    XCTAssertGreaterThan(png.count, 1_000)
    if let directory = ProcessInfo.processInfo.environment["NOTELLIGENT_APPKIT_IMAGE_DIR"] {
      let output: URL = URL(fileURLWithPath: directory, isDirectory: true).appendingPathComponent(
        "\(name).png")
      try png.write(to: output)
    }
  }
#endif
