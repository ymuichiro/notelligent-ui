import SwiftUI

/// The semantic role of the confirming action.
public enum NotelligentConfirmationRole: Sendable {
  case normal
  case destructive

  var buttonRole: ButtonRole? {
    switch self {
    case .normal: return nil
    case .destructive: return .destructive
    }
  }
}

extension View {
  /// Overlays a custom modal and removes its underlying content from interaction and accessibility
  /// while it is presented. Apply to the view containing the entire underlying interactive area.
  public func notelligentModalOverlay<Modal: View>(
    isPresented: Bool, @ViewBuilder content: () -> Modal
  ) -> some View {
    self
      .disabled(isPresented)
      .accessibilityHidden(isPresented)
      .allowsHitTesting(!isPresented)
      .overlay {
        if isPresented { content() }
      }
  }

  /// Presents the system alert with a cancel action and a confirming action.
  public func notelligentConfirmation(
    _ title: Text, isPresented: Binding<Bool>, message: Text? = nil,
    confirmTitle: Text, confirmRole: NotelligentConfirmationRole = .normal,
    cancelTitle: Text = Text("Cancel"),
    onConfirm: @escaping () -> Void, onCancel: @escaping () -> Void = {}
  ) -> some View {
    alert(title, isPresented: isPresented) {
      Button(role: .cancel, action: onCancel) { cancelTitle }
      Button(role: confirmRole.buttonRole, action: onConfirm) { confirmTitle }
    } message: {
      if let message { message }
    }
  }
}

/// A bounded scrolling surface for an explicitly presented modal.
/// The caller owns presentation, background interaction and dismissal policy.
public struct NotelligentModalSurface<Content: View, Actions: View, Background: View>: View {
  @AccessibilityFocusState private var headingFocused: Bool

  private let title: Text
  private let maximumWidth: CGFloat
  private let maximumHeight: CGFloat
  private let clearance: EdgeInsets
  private let outerPadding: CGFloat
  private let contentPadding: CGFloat
  private let scrollAccessibilityIdentifier: String?
  private let dimmingColor: Color
  private let content: Content
  private let actions: Actions
  private let background: Background

  /// Provide extra clearance for window controls or an intentionally occupied area.
  /// `background` fills the bounded surface and can use a custom opaque or translucent appearance.
  public init(
    title: Text, maximumWidth: CGFloat = 480, maximumHeight: CGFloat = 700,
    clearance: EdgeInsets = EdgeInsets(), outerPadding: CGFloat = 16,
    contentPadding: CGFloat = 16, scrollAccessibilityIdentifier: String? = nil,
    dimmingColor: Color = .black.opacity(0.35),
    @ViewBuilder content: () -> Content, @ViewBuilder actions: () -> Actions,
    @ViewBuilder background: () -> Background
  ) {
    self.title = title
    self.maximumWidth = maximumWidth
    self.maximumHeight = maximumHeight
    self.clearance = clearance
    self.outerPadding = outerPadding
    self.contentPadding = contentPadding
    self.scrollAccessibilityIdentifier = scrollAccessibilityIdentifier
    self.dimmingColor = dimmingColor
    self.content = content()
    self.actions = actions()
    self.background = background()
  }

  public var body: some View {
    ZStack {
      dimmingColor
        .ignoresSafeArea()
        .contentShape(Rectangle())
        .onTapGesture {}
        .accessibilityHidden(true)

      scrollingContent
        .frame(maxWidth: maximumWidth, maxHeight: maximumHeight)
        .background {
          background
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
        .padding(outerPadding)
        .padding(clearance)
    }
    .accessibilityElement(children: .contain)
    .accessibilityAddTraits(.isModal)
    .onAppear { headingFocused = true }
  }

  @ViewBuilder
  private var scrollingContent: some View {
    let scrollView = ScrollView {
      VStack(alignment: .leading, spacing: 20) {
        title
          .font(.headline)
          .fixedSize(horizontal: false, vertical: true)
          .accessibilityAddTraits(.isHeader)
          .accessibilityFocused($headingFocused)
        content
        VStack(spacing: 12) { actions }
          .frame(maxWidth: .infinity)
      }
      .padding(contentPadding)
      .frame(maxWidth: .infinity, alignment: .leading)
    }
    if let scrollAccessibilityIdentifier {
      scrollView.accessibilityIdentifier(scrollAccessibilityIdentifier)
    } else {
      scrollView
    }
  }
}

extension NotelligentModalSurface
where Background == NotelligentFloatingSurface<RoundedRectangle> {
  /// Uses an opaque neutral surface by default.
  public init(
    title: Text, maximumWidth: CGFloat = 480, maximumHeight: CGFloat = 700,
    clearance: EdgeInsets = EdgeInsets(), outerPadding: CGFloat = 16,
    contentPadding: CGFloat = 16, scrollAccessibilityIdentifier: String? = nil,
    dimmingColor: Color = .black.opacity(0.35),
    @ViewBuilder content: () -> Content, @ViewBuilder actions: () -> Actions
  ) {
    self.init(
      title: title, maximumWidth: maximumWidth, maximumHeight: maximumHeight,
      clearance: clearance, outerPadding: outerPadding, contentPadding: contentPadding,
      scrollAccessibilityIdentifier: scrollAccessibilityIdentifier, dimmingColor: dimmingColor,
      content: content, actions: actions
    ) {
      NotelligentFloatingSurface(shape: RoundedRectangle(cornerRadius: 20), prefersGlass: false)
    }
  }
}
