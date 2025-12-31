import Cocoa

/// Gatekeeper Dialog - Confirmation before browser OAuth launch.
/// Per UX research, users felt "startled" when the browser opened unexpectedly.
class GatekeeperDialog: NSWindow {
    
    init() {
        super.init(
            contentRect: NSRect(x: 0, y: 0, width: 400, height: 180),
            styleMask: [.titled, .closable],
            backing: .buffered,
            defer: false
        )
        
        title = "Doclayer - Sign In"
        isReleasedWhenClosed = false
        center()
        
        setupUI()
    }
    
    private func setupUI() {
        let contentView = NSView(frame: contentRect(forFrameRect: frame))
        contentView.wantsLayer = true
        contentView.layer?.backgroundColor = NSColor(calibratedRed: 0.12, green: 0.12, blue: 0.18, alpha: 1.0).cgColor
        
        // Title label
        let titleLabel = NSTextField(labelWithString: "Sign in to Doclayer")
        titleLabel.font = NSFont.boldSystemFont(ofSize: 20)
        titleLabel.textColor = .white
        titleLabel.frame = NSRect(x: 30, y: 130, width: 340, height: 30)
        contentView.addSubview(titleLabel)
        
        // Description label
        let descLabel = NSTextField(wrappingLabelWithString: "Your browser will open to sign in securely. You can verify the URL and use your password manager.")
        descLabel.font = NSFont.systemFont(ofSize: 13)
        descLabel.textColor = NSColor(calibratedWhite: 0.7, alpha: 1.0)
        descLabel.frame = NSRect(x: 30, y: 70, width: 340, height: 50)
        contentView.addSubview(descLabel)
        
        // Cancel button
        let cancelButton = NSButton(title: "Cancel", target: self, action: #selector(cancelClicked))
        cancelButton.bezelStyle = .rounded
        cancelButton.frame = NSRect(x: 180, y: 20, width: 90, height: 32)
        contentView.addSubview(cancelButton)
        
        // Connect button
        let connectButton = NSButton(title: "Connect Account", target: self, action: #selector(connectClicked))
        connectButton.bezelStyle = .rounded
        connectButton.keyEquivalent = "\r" // Enter key
        connectButton.frame = NSRect(x: 280, y: 20, width: 100, height: 32)
        contentView.addSubview(connectButton)
        
        self.contentView = contentView
    }
    
    @objc private func cancelClicked() {
        NSApp.stopModal(withCode: .cancel)
        close()
    }
    
    @objc private func connectClicked() {
        NSApp.stopModal(withCode: .OK)
        close()
    }
    
    func runModal() -> NSApplication.ModalResponse {
        return NSApp.runModal(for: self)
    }
}
