#if os(macOS)
  import AppKit

  struct FloatingSurfaceAccessibility {
    let reduceTransparency: Bool
    let increaseContrast: Bool
  }

  /// A single material for content in a custom transparent floating panel.
  /// Native popovers already supply their own material.
  @MainActor public final class NotelligentFloatingSurfaceView: NSView {
    public let contentView: NSView
    let materialView: NSView
    private let opaqueColor: NotelligentNeutralColor
    private let accessibility: () -> FloatingSurfaceAccessibility
    private let notifications: NotificationCenter

    public convenience init(
      contentView: NSView? = nil, cornerRadius: CGFloat = 12,
      opaqueColor: NotelligentNeutralColor = .surface
    ) {
      let workspace: NSWorkspace = .shared
      self.init(
        contentView: contentView ?? NSView(), cornerRadius: cornerRadius, opaqueColor: opaqueColor,
        notifications: workspace.notificationCenter,
        accessibility: {
          FloatingSurfaceAccessibility(
            reduceTransparency: workspace.accessibilityDisplayShouldReduceTransparency,
            increaseContrast: workspace.accessibilityDisplayShouldIncreaseContrast)
        })
    }

    init(
      contentView: NSView, cornerRadius: CGFloat, opaqueColor: NotelligentNeutralColor,
      notifications: NotificationCenter, accessibility: @escaping () -> FloatingSurfaceAccessibility
    ) {
      let radius: CGFloat = cornerRadius.isFinite ? max(0, cornerRadius) : 12
      self.contentView = contentView
      self.opaqueColor = opaqueColor
      self.accessibility = accessibility
      self.notifications = notifications
      materialView = Self.makeMaterial(cornerRadius: radius)
      super.init(frame: .zero)
      wantsLayer = true
      layer?.cornerRadius = radius
      layer?.masksToBounds = true
      materialView.setAccessibilityElement(false)
      addSubview(materialView)
      addSubview(contentView)
      materialView.translatesAutoresizingMaskIntoConstraints = false
      contentView.translatesAutoresizingMaskIntoConstraints = false
      NSLayoutConstraint.activate([
        materialView.leadingAnchor.constraint(equalTo: leadingAnchor),
        materialView.trailingAnchor.constraint(equalTo: trailingAnchor),
        materialView.topAnchor.constraint(equalTo: topAnchor),
        materialView.bottomAnchor.constraint(equalTo: bottomAnchor),
        contentView.leadingAnchor.constraint(equalTo: leadingAnchor),
        contentView.trailingAnchor.constraint(equalTo: trailingAnchor),
        contentView.topAnchor.constraint(equalTo: topAnchor),
        contentView.bottomAnchor.constraint(equalTo: bottomAnchor),
      ])
      notifications.addObserver(
        self, selector: #selector(accessibilityOptionsChanged(_:)),
        name: NSWorkspace.accessibilityDisplayOptionsDidChangeNotification, object: nil)
      refreshAppearance()
    }

    public required init?(coder: NSCoder) { nil }

    deinit { notifications.removeObserver(self) }

    public override func viewDidChangeEffectiveAppearance() {
      super.viewDidChangeEffectiveAppearance()
      refreshAppearance()
    }

    public override func viewDidMoveToWindow() {
      super.viewDidMoveToWindow()
      refreshAppearance()
    }

    @objc nonisolated private func accessibilityOptionsChanged(_ notification: Notification) {
      Task { @MainActor [weak self] in self?.refreshAppearance() }
    }

    private func refreshAppearance() {
      let options: FloatingSurfaceAccessibility = accessibility()
      let opaque: Bool = options.reduceTransparency || options.increaseContrast
      let appearance: NSAppearance = effectiveAppearance
      let dark: Bool = appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua
      materialView.isHidden = opaque
      // CGColor stored in a layer cannot follow dynamic NSColor appearances itself.
      appearance.performAsCurrentDrawingAppearance {
        layer?.backgroundColor = (opaque ? opaqueColor.nsColor : NSColor.clear).cgColor
      }
      layer?.borderWidth = options.increaseContrast ? 1 : 0
      layer?.borderColor = (dark ? NSColor.white : NSColor.black).cgColor
    }

    static func makeMaterial(cornerRadius: CGFloat, allowsGlass: Bool = true) -> NSView {
      // Apple SDKs before macOS 26 do not declare NSGlassEffectView, even if
      // the package's deployment target is guarded by a runtime check.
      #if compiler(>=6.2)
        if allowsGlass, #available(macOS 26, *) {
          let glass: NSGlassEffectView = NSGlassEffectView()
          glass.style = .regular
          glass.cornerRadius = cornerRadius
          glass.contentView = NSView()
          return glass
        }
      #endif
      let material: NSVisualEffectView = NSVisualEffectView()
      material.material = .popover
      material.blendingMode = .behindWindow
      material.state = .followsWindowActiveState
      return material
    }
  }
#endif
