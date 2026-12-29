#if os(macOS)
  import AppKit

  /// A native modal panel with an arbitrary body and standard confirmation and cancellation actions.
  @MainActor public final class NotelligentModalPanel: NSPanel {
    enum Action { case confirm, cancel }

    let confirmationButton: NSButton
    let cancellationButton: NSButton
    private var runningModal = false

    public init(
      title: String, content: NSView, confirmTitle: String, cancelTitle: String,
      preferredWidth: CGFloat = 368
    ) {
      confirmationButton = NSButton(title: confirmTitle, target: nil, action: nil)
      cancellationButton = NSButton(title: cancelTitle, target: nil, action: nil)
      let width: CGFloat = preferredWidth.isFinite && preferredWidth > 48 ? preferredWidth : 368
      super.init(
        contentRect: NSRect(x: 0, y: 0, width: width, height: 160),
        styleMask: [.titled, .fullSizeContentView], backing: .buffered, defer: false)
      self.title = title
      titleVisibility = .hidden
      titlebarAppearsTransparent = true
      isMovableByWindowBackground = true
      isReleasedWhenClosed = false

      let surface: ModalCanvas = ModalCanvas(frame: contentLayoutRect)
      contentView = surface
      let heading: NSTextField = NSTextField(wrappingLabelWithString: title)
      heading.font = .systemFont(ofSize: 18, weight: .semibold)
      heading.textColor = NotelligentNeutralColor.primaryText.nsColor
      heading.setAccessibilityElement(true)

      confirmationButton.setButtonType(.momentaryPushIn)
      confirmationButton.bezelStyle = .rounded
      confirmationButton.controlSize = .large
      confirmationButton.keyEquivalent = "\r"
      confirmationButton.target = self
      confirmationButton.action = #selector(confirm)
      cancellationButton.bezelStyle = .rounded
      cancellationButton.showsBorderOnlyWhileMouseInside = true
      cancellationButton.contentTintColor = NotelligentNeutralColor.primaryText.nsColor
      cancellationButton.controlSize = .large
      cancellationButton.keyEquivalent = "\u{1b}"
      cancellationButton.target = self
      cancellationButton.action = #selector(cancel(_:))

      let actions: NSStackView = NSStackView(views: [cancellationButton, confirmationButton])
      actions.orientation = .horizontal
      actions.alignment = .centerY
      actions.spacing = 8
      actions.translatesAutoresizingMaskIntoConstraints = false
      let footer: NSView = NSView()
      footer.addSubview(actions)

      let margin: CGFloat = 24
      let body: NSStackView = NSStackView(views: [heading, content, footer])
      body.orientation = .vertical
      body.alignment = .leading
      body.spacing = 16
      body.setCustomSpacing(22, after: content)
      body.edgeInsets = NSEdgeInsets(top: margin, left: margin, bottom: 20, right: margin)
      body.translatesAutoresizingMaskIntoConstraints = false
      surface.addSubview(body)

      // A translated action label must not be compressed to fit a preferred width.
      let actionWidth: CGFloat = actions.fittingSize.width + 2 * margin
      let fittingWidth: CGFloat = max(width, actionWidth)
      NSLayoutConstraint.activate([
        body.widthAnchor.constraint(equalToConstant: fittingWidth),
        body.topAnchor.constraint(equalTo: surface.topAnchor),
        body.leadingAnchor.constraint(equalTo: surface.leadingAnchor),
        content.widthAnchor.constraint(equalTo: body.widthAnchor, constant: -2 * margin),
        heading.widthAnchor.constraint(equalTo: content.widthAnchor),
        footer.widthAnchor.constraint(equalTo: content.widthAnchor),
        actions.leadingAnchor.constraint(greaterThanOrEqualTo: footer.leadingAnchor),
        actions.trailingAnchor.constraint(equalTo: footer.trailingAnchor),
        actions.topAnchor.constraint(equalTo: footer.topAnchor),
        actions.bottomAnchor.constraint(equalTo: footer.bottomAnchor),
      ])
      body.layoutSubtreeIfNeeded()
      setContentSize(body.fittingSize)
      defaultButtonCell = confirmationButton.cell as? NSButtonCell
    }

    /// Presents the panel when the caller requests it and returns the native modal response.
    /// The caller manages application activation and the body keeps unsaved edits until `.OK`.
    public func runModal(initialFocus: NSView? = nil) -> NSApplication.ModalResponse {
      guard !runningModal else { return .abort }
      runningModal = true
      defer {
        runningModal = false
        if isVisible { close() }
      }
      recalculateKeyViewLoop()
      initialFirstResponder = initialFocus
      center()
      let application: NSApplication = .shared
      makeKeyAndOrderFront(nil)
      return application.runModal(for: self)
    }

    /// Programmatic dismissal has the same result as cancellation for this panel's modal session.
    public override func close() {
      if NSApplication.shared.modalWindow === self {
        NSApplication.shared.stopModal(withCode: .cancel)
      }
      super.close()
    }

    @objc private func confirm() { finish(.confirm) }

    @objc private func cancel(_ sender: Any?) { finish(.cancel) }

    public override func cancelOperation(_ sender: Any?) { finish(.cancel) }

    func response(for action: Action) -> NSApplication.ModalResponse? {
      switch action {
      case .confirm:
        // Let the current editor validate or commit its value before accepting.
        return makeFirstResponder(nil) ? .OK : nil
      case .cancel:
        return .cancel
      }
    }

    private func finish(_ action: Action) {
      // A nested or unrelated modal session must never be ended by this panel.
      let application: NSApplication = .shared
      guard application.modalWindow === self, let response = response(for: action) else { return }
      application.stopModal(withCode: response)
    }
  }

  @MainActor private final class ModalCanvas: NSView {
    override var isOpaque: Bool { true }

    override func viewDidChangeEffectiveAppearance() {
      super.viewDidChangeEffectiveAppearance()
      needsDisplay = true
    }

    override func draw(_ dirtyRect: NSRect) {
      NotelligentNeutralColor.background.nsColor.setFill()
      dirtyRect.fill()
    }
  }
#endif
