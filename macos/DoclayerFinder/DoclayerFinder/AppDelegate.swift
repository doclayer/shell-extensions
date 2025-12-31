import Cocoa

/// Main application delegate for Doclayer Finder Extension container app.
/// This app hosts the Finder Sync Extension and provides a minimal UI.
@main
class AppDelegate: NSObject, NSApplicationDelegate {
    
    var statusItem: NSStatusItem?
    
    func applicationDidFinishLaunching(_ notification: Notification) {
        // Create menu bar item
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        
        if let button = statusItem?.button {
            button.image = NSImage(systemSymbolName: "doc.text.magnifyingglass", accessibilityDescription: "Doclayer")
        }
        
        let menu = NSMenu()
        
        // Check authentication status
        let client = DoclayerLocalClient()
        let isAuthenticated = client.isAuthenticated()
        
        if isAuthenticated {
            if let email = client.getUserEmail() {
                menu.addItem(NSMenuItem(title: "Signed in as \(email)", action: nil, keyEquivalent: ""))
                menu.addItem(NSMenuItem.separator())
            }
            menu.addItem(NSMenuItem(title: "Open Doclayer", action: #selector(openDoclayer), keyEquivalent: "o"))
            menu.addItem(NSMenuItem.separator())
            menu.addItem(NSMenuItem(title: "Sign Out", action: #selector(signOut), keyEquivalent: ""))
        } else {
            menu.addItem(NSMenuItem(title: "Sign In to Doclayer...", action: #selector(signIn), keyEquivalent: ""))
        }
        
        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: "Quit", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))
        
        statusItem?.menu = menu
        
        // Show welcome message on first launch
        if !UserDefaults.standard.bool(forKey: "hasLaunchedBefore") {
            showWelcomeMessage()
            UserDefaults.standard.set(true, forKey: "hasLaunchedBefore")
        }
    }
    
    @objc func openDoclayer() {
        if let url = URL(string: "https://app.doclayer.ai") {
            NSWorkspace.shared.open(url)
        }
    }
    
    @objc func signIn() {
        // Show gatekeeper dialog before browser launch
        let dialog = GatekeeperDialog()
        if dialog.runModal() == .OK {
            if let url = URL(string: "https://app.doclayer.ai/auth/login?source=finder-extension") {
                NSWorkspace.shared.open(url)
            }
        }
    }
    
    @objc func signOut() {
        let client = DoclayerLocalClient()
        client.clearAuthState()
        
        // Refresh menu
        applicationDidFinishLaunching(Notification(name: Notification.Name("")))
    }
    
    func showWelcomeMessage() {
        let alert = NSAlert()
        alert.messageText = "Doclayer Finder Extension"
        alert.informativeText = """
            The Doclayer extension is now active.
            
            Right-click on documents in Finder to access Doclayer actions:
            - Analyze: Process document with AI
            - Ask: Ask questions about the document
            - Export: Export analysis results
            
            You can find Doclayer in your menu bar.
            """
        alert.alertStyle = .informational
        alert.addButton(withTitle: "OK")
        alert.runModal()
    }
    
    func applicationWillTerminate(_ notification: Notification) {
        // Cleanup
    }
    
    func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool {
        return true
    }
}
