import SwiftUI

/// A native button for the main action in a view.
public struct NotelligentPrimaryButton<Label: View>: View {
  private let action: () -> Void
  private let label: Label

  public init(action: @escaping () -> Void, @ViewBuilder label: () -> Label) {
    self.action = action
    self.label = label()
  }

  public var body: some View {
    Button(action: action) { label }
      .notelligentPrimaryAction()
  }
}

extension NotelligentPrimaryButton where Label == Text {
  public init(_ title: LocalizedStringKey, action: @escaping () -> Void) {
    self.init(action: action) { Text(title) }
  }
}

/// An icon-only native button with a required accessible name.
public struct NotelligentIconButton<Icon: View>: View {
  private let icon: Icon
  private let accessibilityLabel: Text
  private let minimumSize: CGFloat?
  private let role: ButtonRole?
  private let action: () -> Void

  /// Supply a minimum size to override the platform default.
  /// The default on iOS and iPadOS is 44 points. On macOS, the system sizes the control.
  public init(
    accessibilityLabel: Text, minimumSize: CGFloat? = nil, role: ButtonRole? = nil,
    action: @escaping () -> Void, @ViewBuilder icon: () -> Icon
  ) {
    self.icon = icon()
    self.accessibilityLabel = accessibilityLabel
    #if os(iOS)
      self.minimumSize = minimumSize ?? 44
    #else
      self.minimumSize = minimumSize
    #endif
    self.role = role
    self.action = action
  }

  public var body: some View {
    Button(role: role, action: action) {
      icon
        .frame(minWidth: minimumSize, minHeight: minimumSize)
        .contentShape(Rectangle())
    }
    .accessibilityLabel(accessibilityLabel)
  }
}

extension NotelligentIconButton where Icon == Image {
  public init(
    systemName: String, accessibilityLabel: Text, minimumSize: CGFloat? = nil,
    role: ButtonRole? = nil, action: @escaping () -> Void
  ) {
    self.init(
      accessibilityLabel: accessibilityLabel, minimumSize: minimumSize, role: role,
      action: action
    ) {
      Image(systemName: systemName)
    }
  }
}
