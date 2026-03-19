import Cocoa

// Setup the shared application instance
let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate

// Set the activation policy to accessory so it does not appear in the Dock
app.setActivationPolicy(.accessory)

// Run the main event loop
_ = NSApplicationMain(CommandLine.argc, CommandLine.unsafeArgv)
