import AppIntents
import SwiftUI
import WidgetKit

// Home-screen widgets (WidgetKit extension target "DomownikWidgets", see docs/native-setup.md). The app writes what
// they show as JSON, already worded in its language (lib/utils/home_widget_snapshot.dart); here it is only laid out.
// Colours: asset catalog colours named after the tokens in docs/design/tokens.json (Surface, Ink, InkMuted, Cobalt,
// OnCobalt, CobaltSoft, OnCobaltSoft), each with a dark appearance.

private let group = "group.space.serverpod.domownik"
private let snapshotKey = "domownik.snapshot"
private let queueKey = "domownik.queue"

struct Row: Decodable, Hashable {
  let id: String?
  let label: String
  let detail: String
}

struct Section: Decodable {
  let title: String
  let empty: String?
  let rows: [Row]?
  let count: Int?
  let more: String?
  let open: String?
}

struct Balance: Decodable {
  let title: String
  let label: String
  let amount: String
  let open: String
}

struct ActionLink: Decodable {
  let label: String
  let open: String
}

struct Snapshot: Decodable {
  let shopping: Section
  let tasks: Section
  let supplies: Section
  let deadlines: Section
  let balance: Balance
  let expense: ActionLink

  static func load() -> Snapshot? {
    guard let json = UserDefaults(suiteName: group)?.string(forKey: snapshotKey),
      let data = json.data(using: .utf8)
    else { return nil }
    return try? JSONDecoder().decode(Snapshot.self, from: data)
  }
}

struct Entry: TimelineEntry {
  let date: Date
  let snapshot: Snapshot?
}

struct Provider: TimelineProvider {
  func placeholder(in context: Context) -> Entry { Entry(date: .now, snapshot: nil) }

  func getSnapshot(in context: Context, completion: @escaping (Entry) -> Void) {
    completion(Entry(date: .now, snapshot: Snapshot.load()))
  }

  // The app reloads the timelines whenever the data changes (HomeWidget.updateWidget).
  func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> Void) {
    completion(Timeline(entries: [Entry(date: .now, snapshot: Snapshot.load())], policy: .never))
  }
}

/// Ticks a row off on the widget (iOS 17): queued for the app, and the row disappears at once.
@available(iOS 17.0, *)
struct CheckShoppingItemIntent: AppIntent {
  static var title: LocalizedStringResource = "Odhacz z listy"

  @Parameter(title: "Pozycja") var id: String

  init() {}
  init(id: String) { self.id = id }

  func perform() async throws -> some IntentResult {
    guard let defaults = UserDefaults(suiteName: group) else { return .result() }
    let line = "{\"op\":\"shopping.check\",\"id\":\"\(id)\"}"
    let queue = defaults.string(forKey: queueKey) ?? ""
    defaults.set(queue.isEmpty ? line : queue + "\n" + line, forKey: queueKey)
    if let json = defaults.string(forKey: snapshotKey),
      var object = (try? JSONSerialization.jsonObject(with: Data(json.utf8))) as? [String: Any],
      var shopping = object["shopping"] as? [String: Any],
      let rows = shopping["rows"] as? [[String: Any]]
    {
      let left = rows.filter { ($0["id"] as? String) != id }
      shopping["rows"] = left
      shopping["count"] = max(0, (shopping["count"] as? Int ?? 0) - (rows.count - left.count))
      object["shopping"] = shopping
      if let data = try? JSONSerialization.data(withJSONObject: object) {
        defaults.set(String(data: data, encoding: .utf8), forKey: snapshotKey)
      }
    }
    return .result()
  }
}

struct RowsView: View {
  let section: Section
  let limit: Int

  var body: some View {
    VStack(alignment: .leading, spacing: 4) {
      Text(section.title).font(.subheadline.bold()).foregroundStyle(Color("Ink"))
      let rows = section.rows ?? []
      if rows.isEmpty {
        Text(section.empty ?? "").font(.caption).foregroundStyle(Color("InkMuted"))
      }
      ForEach(rows.prefix(limit), id: \.self) { row in
        HStack {
          Text(row.label).font(.footnote).foregroundStyle(Color("Ink")).lineLimit(1)
          Spacer()
          Text(row.detail).font(.caption).foregroundStyle(Color("InkMuted")).lineLimit(1)
        }
      }
    }
  }
}

struct ShoppingView: View {
  let entry: Entry

  var body: some View {
    if let shopping = entry.snapshot?.shopping {
      VStack(alignment: .leading, spacing: 6) {
        HStack {
          Text(shopping.title).font(.subheadline.bold()).foregroundStyle(Color("Ink"))
          Spacer()
          if let count = shopping.count, count > 0 {
            Text("\(count)").font(.caption).foregroundStyle(Color("InkMuted"))
          }
        }
        let rows = shopping.rows ?? []
        if rows.isEmpty {
          Text(shopping.empty ?? "").font(.footnote).foregroundStyle(Color("InkMuted"))
        }
        ForEach(rows, id: \.self) { row in
          ShoppingRowView(row: row)
        }
        if let more = shopping.more, !more.isEmpty {
          Text(more).font(.caption).foregroundStyle(Color("InkMuted"))
        }
        Spacer(minLength: 0)
      }
      .widgetURL(URL(string: shopping.open ?? ""))
    } else {
      Text("Domownik").foregroundStyle(Color("InkMuted"))
    }
  }
}

struct ShoppingRowView: View {
  let row: Row

  var body: some View {
    let label = HStack(spacing: 8) {
      Image(systemName: "square").foregroundStyle(Color("InkMuted"))
      Text(row.label).font(.footnote).foregroundStyle(Color("Ink")).lineLimit(1)
      Spacer()
      Text(row.detail).font(.caption).foregroundStyle(Color("InkMuted"))
    }
    if #available(iOS 17.0, *), let id = row.id {
      Button(intent: CheckShoppingItemIntent(id: id)) { label }.buttonStyle(.plain)
    } else {
      label
    }
  }
}

struct TodayView: View {
  let entry: Entry

  var body: some View {
    if let snapshot = entry.snapshot {
      VStack(alignment: .leading, spacing: 10) {
        Link(destination: URL(string: snapshot.tasks.open ?? "domownik://app/")!) {
          RowsView(section: snapshot.tasks, limit: 4)
        }
        Link(destination: URL(string: snapshot.supplies.open ?? "domownik://app/")!) {
          RowsView(section: snapshot.supplies, limit: 2)
        }
        Link(destination: URL(string: snapshot.deadlines.open ?? "domownik://app/")!) {
          RowsView(section: snapshot.deadlines, limit: 3)
        }
        Spacer(minLength: 0)
      }
    } else {
      Text("Domownik").foregroundStyle(Color("InkMuted"))
    }
  }
}

struct BalanceView: View {
  let entry: Entry

  var body: some View {
    if let snapshot = entry.snapshot {
      VStack(alignment: .leading, spacing: 4) {
        Text(snapshot.balance.title).font(.caption).foregroundStyle(Color("OnCobaltSoft"))
        Text(snapshot.balance.label).font(.footnote.bold()).foregroundStyle(Color("OnCobaltSoft")).lineLimit(1)
        Text(snapshot.balance.amount).font(.title2.bold()).foregroundStyle(Color("Cobalt"))
        Spacer(minLength: 0)
        Link(destination: URL(string: snapshot.expense.open)!) {
          Text(snapshot.expense.label)
            .font(.footnote.bold())
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .foregroundStyle(Color("OnCobalt"))
            .background(Color("Cobalt"), in: RoundedRectangle(cornerRadius: 16))
        }
      }
      .widgetURL(URL(string: snapshot.balance.open))
    } else {
      Text("Domownik").foregroundStyle(Color("OnCobaltSoft"))
    }
  }
}

extension View {
  @ViewBuilder func widgetBackground(_ color: Color) -> some View {
    if #available(iOS 17.0, *) {
      containerBackground(color, for: .widget)
    } else {
      padding().background(color)
    }
  }
}

struct ShoppingWidget: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: "ShoppingWidget", provider: Provider()) { entry in
      ShoppingView(entry: entry).widgetBackground(Color("Surface"))
    }
    .configurationDisplayName("Lista zakupów")
    .description("Lista zakupów z odhaczaniem.")
    .supportedFamilies([.systemMedium, .systemLarge])
  }
}

struct TodayWidget: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: "TodayWidget", provider: Provider()) { entry in
      TodayView(entry: entry).widgetBackground(Color("Surface"))
    }
    .configurationDisplayName("Dziś")
    .description("Zadania na dziś, sprzęt cukrzycowy i najbliższe terminy.")
    .supportedFamilies([.systemMedium, .systemLarge])
  }
}

struct BalanceWidget: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: "BalanceWidget", provider: Provider()) { entry in
      BalanceView(entry: entry).widgetBackground(Color("CobaltSoft"))
    }
    .configurationDisplayName("Saldo")
    .description("Saldo miesiąca i szybki wydatek.")
    .supportedFamilies([.systemSmall])
  }
}

@main
struct DomownikWidgetBundle: WidgetBundle {
  var body: some Widget {
    ShoppingWidget()
    TodayWidget()
    BalanceWidget()
  }
}
