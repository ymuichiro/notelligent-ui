import SwiftUI

#if os(iOS)
  import UIKit
#endif

#if os(iOS)
  public enum NotelligentPrimaryAction {
    /// A system blue with sufficient contrast against white text on the standard filled button.
    @MainActor public static var uiColor: UIColor {
      let traits: UITraitCollection
      if #available(iOS 17, *) {
        traits = UITraitCollection { mutableTraits in
          mutableTraits.userInterfaceStyle = .light
          mutableTraits.accessibilityContrast = .high
        }
      } else {
        traits = UITraitCollection(traitsFrom: [
          UITraitCollection(userInterfaceStyle: .light),
          UITraitCollection(accessibilityContrast: .high),
        ])
      }
      return UIColor.systemBlue.resolvedColor(with: traits)
    }
  }
#endif

private struct PrimaryActionModifier: ViewModifier {
  func body(content: Content) -> some View {
    #if os(iOS)
      content
        .buttonStyle(.borderedProminent)
        .tint(Color(uiColor: NotelligentPrimaryAction.uiColor))
    #else
      content.buttonStyle(.borderedProminent)
    #endif
  }
}

extension View {
  /// Uses the platform's prominent button style for a primary action.
  public func notelligentPrimaryAction() -> some View {
    modifier(PrimaryActionModifier())
  }
}
