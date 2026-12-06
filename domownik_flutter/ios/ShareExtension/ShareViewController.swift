// Share extension target "ShareExtension" (see docs/native-setup.md): hands what was shared to the app, which puts
// links into a new recipe and files / text into "Do przejrzenia" (lib/app/incoming.dart).
import receive_sharing_intent

class ShareViewController: RSIShareViewController {
  override func shouldAutoRedirect() -> Bool { true }
}
