import AppIntents
import Foundation

/// Commands for the app, kept in the App Group it shares with its extensions. The app applies them when it next
/// opens (lib/providers/quick_commands_provider.dart); the keys match lib/config/shortcuts_config.dart.
enum DomownikQueue {
  static let group = "group.space.serverpod.domownik"
  static let key = "domownik.queue"

  static func append(_ command: [String: String]) {
    guard let defaults = UserDefaults(suiteName: group),
      let data = try? JSONSerialization.data(withJSONObject: command),
      let line = String(data: data, encoding: .utf8)
    else { return }
    let queue = defaults.string(forKey: key) ?? ""
    defaults.set(queue.isEmpty ? line : queue + "\n" + line, forKey: key)
  }
}

/// Siri and Shortcuts: "Dodaj do listy w Domowniku" → "Co dopisać?" → "mleko i chleb". The app does not open; the
/// items reach the shared list the next time it does. Texts: Localizable.xcstrings (Polish is the base language).
@available(iOS 16.0, *)
struct AddToShoppingListIntent: AppIntent {
  static var title: LocalizedStringResource = "Dodaj do listy zakupów"
  static var description = IntentDescription("Dopisuje produkty do wspólnej listy zakupów Domownika.")
  static var openAppWhenRun = false

  @Parameter(title: "Produkty", requestValueDialog: IntentDialog("Co dopisać do listy?"))
  var items: String

  func perform() async throws -> some IntentResult & ProvidesDialog {
    DomownikQueue.append(["op": "shopping.add", "text": items])
    return .result(dialog: IntentDialog("Dopisane do listy: \(items)"))
  }
}

@available(iOS 16.0, *)
struct DomownikShortcuts: AppShortcutsProvider {
  static var appShortcuts: [AppShortcut] {
    AppShortcut(
      intent: AddToShoppingListIntent(),
      phrases: [
        "Dodaj do listy w \(.applicationName)",
        "Dopisz do listy zakupów w \(.applicationName)",
        "Add to my shopping list in \(.applicationName)",
      ],
      shortTitle: "Lista zakupów",
      systemImageName: "basket"
    )
  }
}
