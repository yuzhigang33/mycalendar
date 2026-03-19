import Cocoa
import SwiftUI

class AppDelegate: NSObject, NSApplicationDelegate {
    var statusItem: NSStatusItem!
    var popover: NSPopover!
    // Event monitor to detect clicks outside the popover to dismiss it
    var eventMonitor: Any?

    func applicationDidFinishLaunching(_ aNotification: Notification) {
        // Create the SwiftUI view that provides the calendar contents.
        let contentView = CalendarView(
            closeAction: { [weak self] in
                self?.closePopover(sender: nil)
            },
            quitAction: {
                NSApplication.shared.terminate(nil)
            }
        )
        // Ensure popover background becomes transparent so SwiftUI can handle custom shapes and shadows
        let hostingController = NSHostingController(rootView: contentView)
        hostingController.view.backgroundFilters = [] // Clear any default filters
        
        // Configure the Popover
        let popover = NSPopover()
        // Make the popover size much larger to accommodate all UI elements (top, middle, bottom panels)
        popover.contentSize = NSSize(width: 420, height: 620)
        popover.behavior = .transient
        // Using NSHostingController to wrap our SwiftUI View
        popover.contentViewController = hostingController
        // Try to override the default background with a clear appearance
        popover.appearance = NSAppearance(named: .vibrantDark)
        self.popover = popover

        // Setup the Status Item in the Menu Bar
        self.statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        
        if let button = self.statusItem.button {
            // Using a system calendar icon (macOS 11+)
            button.image = NSImage(systemSymbolName: "calendar", accessibilityDescription: "Calendar")
            button.action = #selector(togglePopover(_:))
            button.target = self
        }
        
        // Monitor for global clicks to close the popover smoothly
        eventMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { [weak self] event in
            if let self = self, self.popover.isShown {
                self.closePopover(sender: event)
            }
        }
    }
    
    func applicationWillTerminate(_ aNotification: Notification) {
        if let eventMonitor = eventMonitor {
            NSEvent.removeMonitor(eventMonitor)
        }
    }

    @objc func togglePopover(_ sender: AnyObject?) {
        if popover.isShown {
            closePopover(sender: sender)
        } else {
            showPopover(sender: sender)
        }
    }

    func showPopover(sender: AnyObject?) {
        if let button = statusItem.button {
            // Add a little bit of macOS native bounce animation implicitly by just using show
            popover.show(relativeTo: button.bounds, of: button, preferredEdge: NSRectEdge.minY)
        }
    }

    func closePopover(sender: AnyObject?) {
        popover.performClose(sender)
    }
}