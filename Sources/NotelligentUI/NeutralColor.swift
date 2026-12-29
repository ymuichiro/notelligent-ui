import SwiftUI

#if os(iOS)
  import UIKit
#elseif os(macOS)
  import AppKit
#endif

/// Opaque neutral colors for custom content. Standard controls retain system semantic colors.
public enum NotelligentNeutralColor: CaseIterable, Sendable {
  case background
  case surface
  case selection
  case primaryText
  case secondaryText

  /// An sRGB value in 0xRRGGBB form.
  public var lightRGB: UInt32 {
    switch self {
    case .background: return 0xFAFAFA
    case .surface: return 0xF1F1F1
    case .selection: return 0xE7E7E7
    case .primaryText: return 0x171717
    case .secondaryText: return 0x626262
    }
  }

  /// An sRGB value in 0xRRGGBB form.
  public var darkRGB: UInt32 {
    switch self {
    case .background: return 0x121212
    case .surface: return 0x1B1B1B
    case .selection: return 0x272727
    case .primaryText: return 0xF2F2F2
    case .secondaryText: return 0xA5A5A5
    }
  }

  /// Resolves a neutral color for an explicitly selected appearance.
  public func color(for scheme: ColorScheme) -> Color {
    let value: UInt32 = scheme == .dark ? darkRGB : lightRGB
    return Color(
      .sRGB,
      red: Double((value >> 16) & 255) / 255,
      green: Double((value >> 8) & 255) / 255,
      blue: Double(value & 255) / 255,
      opacity: 1
    )
  }

  /// A SwiftUI color that adapts to the current system appearance.
  public var color: Color {
    #if os(iOS)
      Color(uiColor: uiColor)
    #else
      Color(nsColor: nsColor)
    #endif
  }

  #if os(iOS)
    /// A UIKit color with light and dark appearance variants.
    public var uiColor: UIColor {
      UIColor { traits in
        let value: UInt32 = traits.userInterfaceStyle == .dark ? darkRGB : lightRGB
        return UIColor(
          red: CGFloat((value >> 16) & 255) / 255,
          green: CGFloat((value >> 8) & 255) / 255,
          blue: CGFloat(value & 255) / 255,
          alpha: 1
        )
      }
    }
  #elseif os(macOS)
    /// An AppKit color with light and dark appearance variants.
    public var nsColor: NSColor {
      NSColor(name: nil) { appearance in
        let value: UInt32 =
          appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua
          ? darkRGB : lightRGB
        return NSColor(
          srgbRed: CGFloat((value >> 16) & 255) / 255,
          green: CGFloat((value >> 8) & 255) / 255,
          blue: CGFloat(value & 255) / 255,
          alpha: 1
        )
      }
    }
  #endif
}
