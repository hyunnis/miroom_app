import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)

    RegisterGeneratedPlugins(registry: flutterViewController)

    super.awakeFromNib()
    // MIROOM_WINDOW_SIZE_BEGIN
    // MI+ROOM macOS initial window content size (logical points).
    DispatchQueue.main.async { [weak self] in
      guard let window = self else { return }
      window.setContentSize(NSSize(width: 402, height: 874))
      window.center()
      // To lock the window size, uncomment the next line:
      // window.styleMask.remove(.resizable)
    }
    // MIROOM_WINDOW_SIZE_END
  }
}
