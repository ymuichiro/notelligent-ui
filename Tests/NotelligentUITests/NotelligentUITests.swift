import NotelligentUI
import SwiftUI
import XCTest

#if os(iOS)
  import UIKit
#elseif os(macOS)
  import AppKit
#endif

final class NotelligentUITests: XCTestCase {
  func testNeutralRGBValues() {
    let colors: [(NotelligentNeutralColor, UInt32, UInt32)] = [
      (.background, 0xFAFAFA, 0x121212),
      (.surface, 0xF1F1F1, 0x1B1B1B),
      (.selection, 0xE7E7E7, 0x272727),
      (.primaryText, 0x171717, 0xF2F2F2),
      (.secondaryText, 0x626262, 0xA5A5A5),
    ]
    XCTAssertEqual(NotelligentNeutralColor.allCases.count, colors.count)
    for (color, light, dark) in colors {
      XCTAssertEqual(color.lightRGB, light)
      XCTAssertEqual(color.darkRGB, dark)
      XCTAssertEqual(color.rgb(for: .light), light)
      XCTAssertEqual(color.rgb(for: .dark), dark)
      XCTAssertEqual(color.color(for: .light), color.color(for: .light, contrast: .standard))
      XCTAssertEqual(color.color(for: .dark), color.color(for: .dark, contrast: .standard))
      XCTAssertNotEqual(color.color(for: .light), color.color(for: .dark))
    }
  }

  func testIncreasedContrastPaletteChangesSelectionAndSecondaryText() {
    let expected: [(NotelligentNeutralColor, UInt32, UInt32)] = [
      (.background, 0xFAFAFA, 0x121212),
      (.surface, 0xF1F1F1, 0x1B1B1B),
      (.selection, 0xD4D4D4, 0x393939),
      (.primaryText, 0x171717, 0xF2F2F2),
      (.secondaryText, 0x171717, 0xF2F2F2),
    ]
    for (token, light, dark) in expected {
      XCTAssertEqual(token.rgb(for: .light, contrast: .increased), light)
      XCTAssertEqual(token.rgb(for: .dark, contrast: .increased), dark)
      for (scheme, value) in [(ColorScheme.light, light), (.dark, dark)] {
        let color = Color(
          .sRGB,
          red: Double((value >> 16) & 255) / 255,
          green: Double((value >> 8) & 255) / 255,
          blue: Double(value & 255) / 255,
          opacity: 1
        )
        XCTAssertEqual(token.color(for: scheme, contrast: .increased), color)
      }
    }
  }

  func testBothTextColorsMeetContrastOnNeutralSurfaces() {
    let texts: [NotelligentNeutralColor] = [.primaryText, .secondaryText]
    let backgrounds: [NotelligentNeutralColor] = [.background, .surface, .selection]
    for text in texts {
      for background in backgrounds {
        for scheme in [ColorScheme.light, .dark] {
          for preference in [ColorSchemeContrast.standard, .increased] {
            XCTAssertGreaterThanOrEqual(
              contrast(
                text.rgb(for: scheme, contrast: preference),
                background.rgb(for: scheme, contrast: preference)), 4.5)
          }
        }
      }
    }
  }

  #if os(iOS)
    @MainActor
    func testNativeNeutralColorsResolveInBothAppearances() async {
      for token in NotelligentNeutralColor.allCases {
        for contrast in [UIAccessibilityContrast.normal, .high] {
          let light: UITraitCollection = traits(style: .light, contrast: contrast)
          let dark: UITraitCollection = traits(style: .dark, contrast: contrast)
          let color: UIColor = token.uiColor
          XCTAssertEqual(rgb(color.resolvedColor(with: light)), token.lightRGB)
          XCTAssertEqual(rgb(color.resolvedColor(with: dark)), token.darkRGB)
        }
      }
    }

    @MainActor
    func testPrimaryTintMatchesSystemAndMeetsWhiteTextContrast() async {
      let traits: UITraitCollection = traits(style: .light, contrast: .high)
      let expected: UIColor = UIColor.systemBlue.resolvedColor(with: traits)
      let tint: UInt32 = rgb(NotelligentPrimaryAction.uiColor)
      XCTAssertEqual(tint, rgb(expected))
      XCTAssertGreaterThanOrEqual(contrast(tint, 0xFFFFFF), 4.5)
    }

    private func traits(style: UIUserInterfaceStyle, contrast: UIAccessibilityContrast)
      -> UITraitCollection
    {
      if #available(iOS 17, *) {
        return UITraitCollection { mutableTraits in
          mutableTraits.userInterfaceStyle = style
          mutableTraits.accessibilityContrast = contrast
        }
      } else {
        return UITraitCollection(traitsFrom: [
          UITraitCollection(userInterfaceStyle: style),
          UITraitCollection(accessibilityContrast: contrast),
        ])
      }
    }

    private func rgb(_ color: UIColor) -> UInt32 {
      var red: CGFloat = 0
      var green: CGFloat = 0
      var blue: CGFloat = 0
      var alpha: CGFloat = 0
      XCTAssertTrue(color.getRed(&red, green: &green, blue: &blue, alpha: &alpha))
      XCTAssertEqual(alpha, 1, accuracy: 0.001)
      return components(red, green, blue)
    }
  #elseif os(macOS)
    @MainActor
    func testNativeNeutralColorsResolveInBothAppearances() async throws {
      let appearances: [(NSAppearance.Name, Bool)] = [
        (.aqua, false), (.darkAqua, true),
        (.accessibilityHighContrastAqua, false), (.accessibilityHighContrastDarkAqua, true),
      ]
      for token in NotelligentNeutralColor.allCases {
        let color: NSColor = token.nsColor
        for (name, dark) in appearances {
          let appearance: NSAppearance = try XCTUnwrap(NSAppearance(named: name))
          appearance.performAsCurrentDrawingAppearance {
            let resolved: NSColor? = color.usingColorSpace(.sRGB)
            guard let resolved else {
              XCTFail("Could not resolve the neutral color to sRGB")
              return
            }
            XCTAssertEqual(resolved.alphaComponent, 1, accuracy: 0.001)
            XCTAssertEqual(
              components(resolved.redComponent, resolved.greenComponent, resolved.blueComponent),
              dark ? token.darkRGB : token.lightRGB
            )
          }
        }
      }
    }
  #endif

  private func components(_ red: CGFloat, _ green: CGFloat, _ blue: CGFloat) -> UInt32 {
    (UInt32((red * 255).rounded()) << 16)
      | (UInt32((green * 255).rounded()) << 8)
      | UInt32((blue * 255).rounded())
  }

  private func contrast(_ first: UInt32, _ second: UInt32) -> Double {
    let a: Double = luminance(first)
    let b: Double = luminance(second)
    return (max(a, b) + 0.05) / (min(a, b) + 0.05)
  }

  private func luminance(_ rgb: UInt32) -> Double {
    let weights: [Double] = [0.2126, 0.7152, 0.0722]
    let channels: [Double] = [16, 8, 0].map { Double((rgb >> $0) & 255) / 255 }
    return zip(channels, weights).reduce(0) { sum, item in
      let (value, weight) = item
      let linear: Double =
        value <= 0.04045
        ? value / 12.92 : pow((value + 0.055) / 1.055, 2.4)
      return sum + weight * linear
    }
  }
}
