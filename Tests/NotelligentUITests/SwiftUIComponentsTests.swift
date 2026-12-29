import SwiftUI
import XCTest

@testable import NotelligentUI

final class SwiftUIComponentsTests: XCTestCase {
  func testFloatingSurfaceSelectsMaterialOrOpaqueFallback() {
    let cases: [(Bool, Bool, Bool, Bool, FloatingSurfaceMode)] = [
      (true, false, false, true, .glass),
      (true, false, false, false, .material),
      (true, true, false, true, .opaque),
      (true, true, false, false, .opaque),
      (true, false, true, true, .opaque),
      (true, false, true, false, .opaque),
      (false, false, false, true, .opaque),
      (false, true, true, false, .opaque),
    ]
    for (prefersGlass, reduceTransparency, increasedContrast, supportsGlass, expected) in cases {
      XCTAssertEqual(
        FloatingSurfaceMode(
          prefersGlass: prefersGlass, reduceTransparency: reduceTransparency,
          increasedContrast: increasedContrast, supportsGlass: supportsGlass), expected)
    }
  }

  func testBoundaryPoliciesPreserveAccessibilityAndOpaquePreferences() {
    XCTAssertFalse(
      NotelligentFloatingBorder.increasedContrast.isVisible(
        isOpaque: true, increasedContrast: false))
    XCTAssertTrue(
      NotelligentFloatingBorder.increasedContrast.isVisible(isOpaque: true, increasedContrast: true)
    )
    XCTAssertTrue(
      NotelligentFloatingBorder.whenOpaque.isVisible(isOpaque: true, increasedContrast: false))
    XCTAssertFalse(
      NotelligentFloatingBorder.whenOpaque.isVisible(isOpaque: false, increasedContrast: false))
    XCTAssertFalse(
      NotelligentFloatingBorder.never.isVisible(isOpaque: true, increasedContrast: true))
  }

  func testConfirmationRolesUseNativeSemantics() {
    XCTAssertNil(NotelligentConfirmationRole.normal.buttonRole)
    XCTAssertEqual(NotelligentConfirmationRole.destructive.buttonRole, .destructive)
  }

  @MainActor
  func testIconButtonKeepsRequestedMinimumInteractiveLabelSize() async throws {
    let view = NotelligentIconButton(
      systemName: "xmark", accessibilityLabel: Text("Close"), minimumSize: 44, action: {}
    )
    .buttonStyle(.plain)
    let image: CGImage = try render(view)
    XCTAssertGreaterThanOrEqual(image.width, 44)
    XCTAssertGreaterThanOrEqual(image.height, 44)
  }

  @MainActor
  func testIconMenuAcceptsNativeItemsAndCustomIconSize() async throws {
    let systemIconMenu = NotelligentIconMenu(
      systemName: "ellipsis", accessibilityLabel: Text("Options"), minimumSize: 44
    ) {
      Button("Rename", action: {})
      Button("Delete", role: .destructive, action: {})
    }
    let customIconMenu = NotelligentIconMenu(
      accessibilityLabel: Text("Options"), minimumSize: 48
    ) {
      Section("Actions") {
        Button("Rename", action: {})
      }
    } icon: {
      Image(systemName: "gearshape")
        .font(.title3)
    }
    let menus = HStack(spacing: 0) {
      systemIconMenu
      customIconMenu
    }
    #if os(macOS)
      let native = HStack(spacing: 0) {
        Menu {
          Button("Rename", action: {})
          Button("Delete", role: .destructive, action: {})
        } label: {
          Image(systemName: "ellipsis")
            .frame(minWidth: 44, minHeight: 44)
            .contentShape(Rectangle())
        }
        Menu {
          Section("Actions") {
            Button("Rename", action: {})
          }
        } label: {
          Image(systemName: "gearshape")
            .font(.title3)
            .frame(minWidth: 48, minHeight: 48)
            .contentShape(Rectangle())
        }
      }
      let image: CGImage = try render(
        menus.menuStyle(.borderlessButton).menuIndicator(.hidden).fixedSize())
      let nativeImage: CGImage = try render(
        native.menuStyle(.borderlessButton).menuIndicator(.hidden).fixedSize())
      XCTAssertEqual(image.width, nativeImage.width)
      XCTAssertEqual(image.height, nativeImage.height)
    #else
      let image: CGImage = try render(menus)
      XCTAssertGreaterThanOrEqual(image.width, 92)
      XCTAssertGreaterThanOrEqual(image.height, 48)
    #endif
  }

  @MainActor
  func testIconMenuUsesPlatformDefaultSize() async throws {
    let menu = NotelligentIconMenu(systemName: "ellipsis", accessibilityLabel: Text("Options")) {
      Button("Rename", action: {})
    }
    let image: CGImage = try render(menu.fixedSize())
    #if os(macOS)
      let native = Menu {
        Button("Rename", action: {})
      } label: {
        Image(systemName: "ellipsis")
      }
      let nativeImage: CGImage = try render(native.fixedSize())
      XCTAssertEqual(image.width, nativeImage.width)
      XCTAssertEqual(image.height, nativeImage.height)
    #else
      XCTAssertGreaterThanOrEqual(image.width, 44)
      XCTAssertGreaterThanOrEqual(image.height, 44)
    #endif
  }

  @MainActor
  func testModalOverlayChangesOnlyUnderlyingEnabledStateAndRestoresContent() async throws {
    func presentation(_ presented: Bool) -> some View {
      EnabledStateProbe()
        .frame(width: 80, height: 80)
        .notelligentModalOverlay(isPresented: presented) {
          EnabledStateProbe()
            .frame(width: 20, height: 20)
        }
    }

    let closed: CGImage = try render(presentation(false))
    XCTAssertEqual(try pixel(closed, x: 5, y: 5), [0, 255, 0, 255])
    XCTAssertEqual(try pixel(closed, x: 40, y: 40), [0, 255, 0, 255])

    let opened: CGImage = try render(presentation(true))
    XCTAssertEqual(try pixel(opened, x: 5, y: 5), [255, 0, 0, 255])
    XCTAssertEqual(try pixel(opened, x: 40, y: 40), [0, 255, 0, 255])

    let dismissed: CGImage = try render(presentation(false))
    XCTAssertEqual(try pixel(dismissed, x: 5, y: 5), [0, 255, 0, 255])
    XCTAssertEqual(try pixel(dismissed, x: 40, y: 40), [0, 255, 0, 255])
  }

  @MainActor
  func testOpaqueFloatingSurfaceUsesCallerColorAndIgnoresGlassScrim() async throws {
    let view = NotelligentFloatingSurface(
      shape: RoundedRectangle(cornerRadius: 12), prefersGlass: false,
      opaqueBackground: Color(red: 1, green: 0, blue: 0), borderPolicy: .never,
      glassScrim: Color.black.opacity(0.9)
    )
    .frame(width: 120, height: 80)
    let image: CGImage = try render(view)
    XCTAssertEqual(image.width, 120)
    XCTAssertEqual(image.height, 80)
    let center: [UInt8] = try pixel(image, x: 60, y: 40)
    XCTAssertGreaterThan(center[0], 245)
    XCTAssertLessThan(center[1], 10)
    XCTAssertLessThan(center[2], 10)
    XCTAssertEqual(center[3], 255)
  }

  @MainActor
  func testComposesPrimaryButtonProgressAndNativeConfirmation() async throws {
    let view = VStack {
      NotelligentPrimaryButton(action: {}) {
        Label("Save", systemImage: "checkmark")
      }
      .disabled(true)
      NotelligentProgressPanel("Loading")
    }
    .notelligentConfirmation(
      Text("Delete item?"), isPresented: .constant(false), message: Text("This cannot be undone."),
      confirmTitle: Text("Delete"), confirmRole: .destructive, onConfirm: {}
    )
    .frame(width: 240, height: 180)
    let image: CGImage = try render(view)
    XCTAssertEqual(image.width, 240)
    XCTAssertEqual(image.height, 180)
  }

  @MainActor
  func testBoundedModalAcceptsWindowClearanceCustomBackgroundAndLongText() async throws {
    let content = NotelligentModalSurface(
      title: Text("Review changes"), maximumWidth: 180, maximumHeight: 160,
      clearance: EdgeInsets(top: 36, leading: 12, bottom: 0, trailing: 0),
      outerPadding: 8, contentPadding: 24, scrollAccessibilityIdentifier: "fixture.modal.scroll",
      dimmingColor: Color(red: 0, green: 0, blue: 0)
    ) {
      Text(String(repeating: "Review the proposed changes before continuing. ", count: 10))
        .fixedSize(horizontal: false, vertical: true)
    } actions: {
      Button("Cancel", role: .cancel, action: {})
        .frame(minHeight: 44)
      NotelligentPrimaryButton("Confirm", action: {})
        .frame(minHeight: 44)
    } background: {
      Color(red: 1, green: 0, blue: 0)
    }
    .environment(\.dynamicTypeSize, .accessibility3)
    .frame(width: 260, height: 240)
    let image: CGImage = try render(content)
    XCTAssertEqual(image.width, 260)
    XCTAssertEqual(image.height, 240)
    // The dimming layer is visible at the window edges and the custom surface is bounded.
    let edge: [UInt8] = try pixel(image, x: 3, y: 3)
    XCTAssertLessThan(edge[0], 10)
    XCTAssertLessThan(edge[1], 10)
    XCTAssertLessThan(edge[2], 10)

    // Sample the custom surface at regular intervals. The bounds detect an
    // absent surface, a clipped surface or a surface that covers window controls.
    var redBounds: CGRect = .null
    for y in stride(from: 0, to: image.height, by: 4) {
      for x in stride(from: 0, to: image.width, by: 4) {
        let color: [UInt8] = try pixel(image, x: x, y: y)
        if color[0] > 245 && color[1] < 10 && color[2] < 10 {
          redBounds = redBounds.union(CGRect(x: x, y: y, width: 1, height: 1))
        }
      }
    }
    XCTAssertFalse(redBounds.isNull)
    XCTAssertGreaterThanOrEqual(redBounds.width, 160)
    XCTAssertLessThanOrEqual(redBounds.width, 180)
    XCTAssertGreaterThanOrEqual(redBounds.height, 140)
    XCTAssertLessThanOrEqual(redBounds.height, 160)
    XCTAssertGreaterThanOrEqual(redBounds.minX, 20)
    XCTAssertGreaterThanOrEqual(redBounds.minY, 44)
  }

  @MainActor
  private func render<V: View>(_ view: V) throws -> CGImage {
    let renderer: ImageRenderer<V> = ImageRenderer(content: view)
    renderer.scale = 1
    return try XCTUnwrap(renderer.cgImage)
  }

  private func pixel(_ image: CGImage, x: Int, y: Int) throws -> [UInt8] {
    let sample: CGImage = try XCTUnwrap(image.cropping(to: CGRect(x: x, y: y, width: 1, height: 1)))
    var rgba: [UInt8] = Array(repeating: 0, count: 4)
    try rgba.withUnsafeMutableBytes { bytes in
      let colorSpace: CGColorSpace = try XCTUnwrap(CGColorSpace(name: CGColorSpace.sRGB))
      let context: CGContext = try XCTUnwrap(
        CGContext(
          data: bytes.baseAddress, width: 1, height: 1, bitsPerComponent: 8,
          bytesPerRow: 4, space: colorSpace,
          bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue))
      context.draw(sample, in: CGRect(x: 0, y: 0, width: 1, height: 1))
    }
    return rgba
  }
}

private struct EnabledStateProbe: View {
  @Environment(\.isEnabled) private var isEnabled: Bool

  var body: some View {
    isEnabled ? Color(red: 0, green: 1, blue: 0) : Color(red: 1, green: 0, blue: 0)
  }
}
