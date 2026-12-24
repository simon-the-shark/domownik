import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)
    self.contentMinSize = NSSize(width: 360, height: 560)
    self.title = "Domownik"

    RegisterGeneratedPlugins(registry: flutterViewController)
    WidgetBridge.shared.attach(to: flutterViewController.engine.binaryMessenger)

    super.awakeFromNib()
  }
}
