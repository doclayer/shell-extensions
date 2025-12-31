import Cocoa
import FinderSync

/// Finder Sync Extension for Doclayer.
/// Provides context menu items and icon badges in Finder.
class FinderSync: FIFinderSync {
    
    private let client = DoclayerLocalClient()
    
    // Supported document extensions
    private let supportedExtensions: Set<String> = [
        "pdf", "docx", "doc", "xlsx", "xls", "pptx", "ppt",
        "txt", "rtf", "odt", "ods", "odp", "csv", "md"
    ]
    
    override init() {
        super.init()
        
        NSLog("DoclayerFinderSync: Extension initialized")
        
        // Watch the user's Documents and Desktop folders by default
        let home = FileManager.default.homeDirectoryForCurrentUser
        var watchedFolders: Set<URL> = []
        
        watchedFolders.insert(home.appendingPathComponent("Documents"))
        watchedFolders.insert(home.appendingPathComponent("Desktop"))
        watchedFolders.insert(home.appendingPathComponent("Downloads"))
        
        FIFinderSyncController.default().directoryURLs = watchedFolders
        
        // Set up badge images
        setupBadges()
    }
    
    private func setupBadges() {
        // Badge for processing state (spinning indicator)
        let processingImage = NSImage(systemSymbolName: "arrow.triangle.2.circlepath", accessibilityDescription: "Processing")
        FIFinderSyncController.default().setBadgeImage(processingImage!, label: "Processing", forBadgeIdentifier: "processing")
        
        // Badge for completed state (checkmark)
        let completedImage = NSImage(systemSymbolName: "checkmark.circle.fill", accessibilityDescription: "Completed")
        FIFinderSyncController.default().setBadgeImage(completedImage!, label: "Completed", forBadgeIdentifier: "completed")
        
        // Badge for failed state (warning)
        let failedImage = NSImage(systemSymbolName: "exclamationmark.triangle.fill", accessibilityDescription: "Failed")
        FIFinderSyncController.default().setBadgeImage(failedImage!, label: "Failed", forBadgeIdentifier: "failed")
    }
    
    // MARK: - Directory Observer
    
    override func beginObservingDirectory(at url: URL) {
        NSLog("DoclayerFinderSync: Begin observing \(url.path)")
    }
    
    override func endObservingDirectory(at url: URL) {
        NSLog("DoclayerFinderSync: End observing \(url.path)")
    }
    
    // MARK: - Badge Management
    
    override func requestBadgeIdentifier(for url: URL) {
        // Check if this is a supported document
        let ext = url.pathExtension.lowercased()
        guard supportedExtensions.contains(ext) else {
            return
        }
        
        // Get status from local database
        let status = client.getFileStatus(url.path)
        
        switch status {
        case .processing, .pending:
            FIFinderSyncController.default().setBadgeIdentifier("processing", for: url)
        case .completed:
            FIFinderSyncController.default().setBadgeIdentifier("completed", for: url)
        case .failed:
            FIFinderSyncController.default().setBadgeIdentifier("failed", for: url)
        case .unknown:
            // No badge
            FIFinderSyncController.default().setBadgeIdentifier("", for: url)
        }
    }
    
    // MARK: - Context Menu
    
    override func menu(for menuKind: FIMenuKind) -> NSMenu {
        let menu = NSMenu(title: "Doclayer")
        
        // Get selected items
        guard let items = FIFinderSyncController.default().selectedItemURLs(),
              !items.isEmpty else {
            return menu
        }
        
        // Filter to supported documents
        let documents = items.filter { url in
            let ext = url.pathExtension.lowercased()
            return supportedExtensions.contains(ext) || url.hasDirectoryPath
        }
        
        guard !documents.isEmpty else {
            return menu
        }
        
        let isAuthenticated = client.isAuthenticated()
        
        if isAuthenticated {
            // Analyze action
            let analyzeItem = NSMenuItem(
                title: "Analyze",
                action: #selector(analyzeDocuments(_:)),
                keyEquivalent: ""
            )
            analyzeItem.target = self
            analyzeItem.representedObject = documents
            menu.addItem(analyzeItem)
            
            // Ask action
            let askItem = NSMenuItem(
                title: "Ask...",
                action: #selector(askAboutDocuments(_:)),
                keyEquivalent: ""
            )
            askItem.target = self
            askItem.representedObject = documents
            menu.addItem(askItem)
            
            // Export action
            let exportItem = NSMenuItem(
                title: "Export",
                action: #selector(exportDocuments(_:)),
                keyEquivalent: ""
            )
            exportItem.target = self
            exportItem.representedObject = documents
            menu.addItem(exportItem)
            
            menu.addItem(NSMenuItem.separator())
            
            // Settings
            let settingsItem = NSMenuItem(
                title: "Settings",
                action: #selector(openSettings(_:)),
                keyEquivalent: ""
            )
            settingsItem.target = self
            menu.addItem(settingsItem)
            
            // Log out
            if let email = client.getUserEmail() {
                let logoutItem = NSMenuItem(
                    title: "Log Out (\(email))",
                    action: #selector(logOut(_:)),
                    keyEquivalent: ""
                )
                logoutItem.target = self
                menu.addItem(logoutItem)
            }
        } else {
            // Sign in action
            let signInItem = NSMenuItem(
                title: "Log in to Doclayer...",
                action: #selector(signIn(_:)),
                keyEquivalent: ""
            )
            signInItem.target = self
            menu.addItem(signInItem)
        }
        
        return menu
    }
    
    // MARK: - Menu Actions
    
    @objc func analyzeDocuments(_ sender: NSMenuItem) {
        guard let urls = sender.representedObject as? [URL] else { return }
        
        for url in urls {
            // Set status to processing
            client.setFileStatus(url.path, status: .processing)
            
            // Request badge update
            FIFinderSyncController.default().setBadgeIdentifier("processing", for: url)
            
            // Execute CLI command
            executeCLI(arguments: ["files", "analyze", url.path])
        }
    }
    
    @objc func askAboutDocuments(_ sender: NSMenuItem) {
        // Open web UI for ask functionality
        if let url = URL(string: "https://app.doclayer.ai/ask") {
            NSWorkspace.shared.open(url)
        }
    }
    
    @objc func exportDocuments(_ sender: NSMenuItem) {
        guard let urls = sender.representedObject as? [URL] else { return }
        
        for url in urls {
            executeCLI(arguments: ["files", "analyze", url.path, "--format", "xlsx"])
        }
    }
    
    @objc func openSettings(_ sender: NSMenuItem) {
        if let url = URL(string: "https://app.doclayer.ai/settings") {
            NSWorkspace.shared.open(url)
        }
    }
    
    @objc func logOut(_ sender: NSMenuItem) {
        client.clearAuthState()
    }
    
    @objc func signIn(_ sender: NSMenuItem) {
        // Show gatekeeper dialog before browser launch
        DispatchQueue.main.async {
            let dialog = GatekeeperDialog()
            if dialog.runModal() == .OK {
                if let url = URL(string: "https://app.doclayer.ai/auth/login?source=finder-extension") {
                    NSWorkspace.shared.open(url)
                }
            }
        }
    }
    
    // MARK: - CLI Execution
    
    private func executeCLI(arguments: [String]) {
        let task = Process()
        
        // Try to find doclayer CLI
        let possiblePaths = [
            "/usr/local/bin/doclayer",
            "/opt/homebrew/bin/doclayer",
            "\(NSHomeDirectory())/.local/bin/doclayer",
            "\(NSHomeDirectory())/Library/Python/3.11/bin/doclayer",
            "\(NSHomeDirectory())/Library/Python/3.12/bin/doclayer"
        ]
        
        var cliPath: String?
        for path in possiblePaths {
            if FileManager.default.fileExists(atPath: path) {
                cliPath = path
                break
            }
        }
        
        guard let path = cliPath else {
            NSLog("DoclayerFinderSync: CLI not found")
            return
        }
        
        task.executableURL = URL(fileURLWithPath: path)
        task.arguments = arguments
        
        do {
            try task.run()
            NSLog("DoclayerFinderSync: Executed CLI with args: \(arguments)")
        } catch {
            NSLog("DoclayerFinderSync: Failed to execute CLI: \(error)")
        }
    }
}
