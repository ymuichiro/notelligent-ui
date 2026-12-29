import SwiftUI

/// Determines when the surface has a visible boundary.
public enum NotelligentFloatingBorder: Sendable {
  case increasedContrast
  case whenOpaque
  case never

  func isVisible(isOpaque: Bool, increasedContrast: Bool) -> Bool {
    switch self {
    case .increasedContrast: return increasedContrast
    case .whenOpaque: return isOpaque
    case .never: return false
    }
  }
}

enum FloatingSurfaceMode: Equatable {
  case glass, material, opaque

  init(prefersGlass: Bool, reduceTransparency: Bool, increasedContrast: Bool, supportsGlass: Bool) {
    if !prefersGlass || reduceTransparency || increasedContrast {
      self = .opaque
    } else {
      self = supportsGlass ? .glass : .material
    }
  }
}

/// One decorative floating surface. Place it behind a group of controls.
public struct NotelligentFloatingSurface<Shape: InsettableShape>: View {
  @Environment(\.accessibilityReduceTransparency) private var reduceTransparency: Bool
  @Environment(\.colorSchemeContrast) private var contrast: ColorSchemeContrast

  private let shape: Shape
  private let prefersGlass: Bool
  private let opaqueBackground: Color
  private let borderColor: Color
  private let borderPolicy: NotelligentFloatingBorder
  private let borderWidth: CGFloat
  private let glassScrim: Color

  /// `glassScrim` can add contrast over changing content, such as video.
  /// It is applied only to translucent surfaces.
  public init(
    shape: Shape, prefersGlass: Bool = true,
    opaqueBackground: Color = NotelligentNeutralColor.surface.color,
    borderColor: Color = .primary, borderPolicy: NotelligentFloatingBorder = .increasedContrast,
    borderWidth: CGFloat = 1, glassScrim: Color = .clear
  ) {
    self.shape = shape
    self.prefersGlass = prefersGlass
    self.opaqueBackground = opaqueBackground
    self.borderColor = borderColor
    self.borderPolicy = borderPolicy
    self.borderWidth = borderWidth
    self.glassScrim = glassScrim
  }

  private var supportsGlass: Bool {
    #if compiler(>=6.2)
      if #available(iOS 26.0, macOS 26.0, *) { return true }
    #endif
    return false
  }

  public var body: some View {
    let increasedContrast: Bool = contrast == .increased
    let mode: FloatingSurfaceMode = FloatingSurfaceMode(
      prefersGlass: prefersGlass, reduceTransparency: reduceTransparency,
      increasedContrast: increasedContrast, supportsGlass: supportsGlass)
    surface(mode: mode)
      .overlay {
        if borderPolicy.isVisible(isOpaque: mode == .opaque, increasedContrast: increasedContrast) {
          shape.strokeBorder(borderColor, lineWidth: borderWidth)
        }
      }
      .allowsHitTesting(false)
      .accessibilityHidden(true)
  }

  @ViewBuilder
  private func surface(mode: FloatingSurfaceMode) -> some View {
    switch mode {
    case .opaque:
      shape.fill(opaqueBackground)
    case .material:
      shape.fill(.regularMaterial).overlay { shape.fill(glassScrim) }
    case .glass:
      #if compiler(>=6.2)
        if #available(iOS 26.0, macOS 26.0, *) {
          shape.fill(glassScrim).glassEffect(.regular, in: shape)
        } else {
          shape.fill(.regularMaterial).overlay { shape.fill(glassScrim) }
        }
      #else
        shape.fill(.regularMaterial).overlay { shape.fill(glassScrim) }
      #endif
    }
  }
}

extension View {
  /// Places a single floating surface behind this view without changing its layout or hit testing.
  public func notelligentFloatingSurface<Shape: InsettableShape>(
    in shape: Shape, prefersGlass: Bool = true,
    opaqueBackground: Color = NotelligentNeutralColor.surface.color,
    borderColor: Color = .primary, borderPolicy: NotelligentFloatingBorder = .increasedContrast,
    borderWidth: CGFloat = 1, glassScrim: Color = .clear
  ) -> some View {
    background {
      NotelligentFloatingSurface(
        shape: shape, prefersGlass: prefersGlass, opaqueBackground: opaqueBackground,
        borderColor: borderColor, borderPolicy: borderPolicy, borderWidth: borderWidth,
        glassScrim: glassScrim)
    }
  }
}

/// An indeterminate progress indicator on a single floating surface.
public struct NotelligentProgressPanel<Label: View>: View {
  private let label: Label
  private let padding: CGFloat
  private let cornerRadius: CGFloat

  public init(
    padding: CGFloat = 16, cornerRadius: CGFloat = 12, @ViewBuilder label: () -> Label
  ) {
    self.label = label()
    self.padding = padding
    self.cornerRadius = cornerRadius
  }

  public var body: some View {
    ProgressView { label }
      .padding(padding)
      .notelligentFloatingSurface(in: RoundedRectangle(cornerRadius: cornerRadius))
  }
}

extension NotelligentProgressPanel where Label == Text {
  public init(_ title: LocalizedStringKey, padding: CGFloat = 16, cornerRadius: CGFloat = 12) {
    self.init(padding: padding, cornerRadius: cornerRadius) { Text(title) }
  }
}

extension NotelligentProgressPanel where Label == EmptyView {
  public init(padding: CGFloat = 16, cornerRadius: CGFloat = 12) {
    self.init(padding: padding, cornerRadius: cornerRadius) { EmptyView() }
  }
}
