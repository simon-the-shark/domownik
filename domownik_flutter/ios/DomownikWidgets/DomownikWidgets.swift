import AppIntents
import SwiftUI
import WidgetKit

// Home-screen widgets (WidgetKit extension target "DomownikWidgets", see docs/native-setup.md). The app writes what
// they show as JSON, already worded in its language (lib/utils/home_widget_snapshot.dart); here it is only laid out,
// with as many rows as fit each size.
// Colours: asset catalog colours named after the tokens in docs/design/tokens.json (Surface, Ink, InkMuted, Cobalt,
// OnCobalt, CobaltSoft, OnCobaltSoft, Mustard, MustardSoft, OnMustardSoft, Sage, Danger), each with a dark appearance.
// The macOS target of the same name (macos/Runner.xcodeproj) compiles this file too; what differs is behind `#if os`.

#if os(macOS)
  // On a Mac the group starts with the team id: such a group needs no provisioning profile (macos/Runner/WidgetBridge.swift).
  private let group = "KWQW4NSRZ4.dev.kowalinski.domownik"
#else
  private let group = "group.dev.kowalinski.domownik"
#endif
private let snapshotKey = "domownik.snapshot"
private let queueKey = "domownik.queue"

/// Tells a running app that a command waits in the queue. On a Mac the app often runs next to its widgets, and it would
/// otherwise take the command only once its window is clicked. On a phone it does so when it comes to the front.
private func announceCommand() {
  #if os(macOS)
    // The app reads the queue at once, so it has to be written by now.
    UserDefaults(suiteName: group)?.synchronize()
    CFNotificationCenterPostNotification(
      CFNotificationCenterGetDarwinNotifyCenter(),
      CFNotificationName("\(group).queue" as CFString), nil, nil, true)
  #endif
}

struct Row: Decodable, Hashable {
  let id: String?
  let label: String
  let detail: String
  /// "task", "supply" or "deadline" (the "Dziś" widget).
  let kind: String?
  let urgent: Bool?
  let open: String?
}

struct ActionLink: Decodable {
  let label: String
  let open: String
}

struct Shopping: Decodable {
  let title: String
  let empty: String
  let count: Int?
  let rows: [Row]?
  let more: String?
  let open: String?
  let add: ActionLink?
}

struct Today: Decodable {
  let title: String
  let date: String?
  let empty: String
  let next: String?
  let rows: [Row]?
  let open: String?
}

struct Tasks: Decodable {
  let title: String
  let empty: String
  let count: Int?
  let rows: [Row]?
  let open: String?
}

struct Countdown: Decodable {
  let value: String
  let unit: String
  let label: String
  let detail: String
  let urgent: Bool?
}

struct Deadlines: Decodable {
  let title: String
  let empty: String?
  let nearest: Countdown?
  let rows: [Row]?
  let more: String?
  let open: String?
}

struct Balance: Decodable {
  let title: String
  let label: String
  let amount: String
  let settled: Bool?
  let open: String
}

/// A snapshot written by an older app version has no `today` or `tasks`: that widget waits until the app publishes
/// again.
struct Snapshot: Decodable {
  let shopping: Shopping
  let today: Today?
  let tasks: Tasks?
  let deadlines: Deadlines?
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
    announceCommand()
    return .result()
  }
}

/// Ticks a task off on the widget (iOS 17): queued for the app, and the row disappears at once.
@available(iOS 17.0, *)
struct CompleteTaskIntent: AppIntent {
  static var title: LocalizedStringResource = "Odhacz zadanie"

  @Parameter(title: "Zadanie") var id: String

  init() {}
  init(id: String) { self.id = id }

  func perform() async throws -> some IntentResult {
    guard let defaults = UserDefaults(suiteName: group) else { return .result() }
    let line = "{\"op\":\"task.done\",\"id\":\"\(id)\"}"
    let queue = defaults.string(forKey: queueKey) ?? ""
    defaults.set(queue.isEmpty ? line : queue + "\n" + line, forKey: queueKey)
    if let json = defaults.string(forKey: snapshotKey),
      var object = (try? JSONSerialization.jsonObject(with: Data(json.utf8))) as? [String: Any],
      var tasks = object["tasks"] as? [String: Any],
      let rows = tasks["rows"] as? [[String: Any]]
    {
      let left = rows.filter { ($0["id"] as? String) != id }
      tasks["rows"] = left
      tasks["count"] = max(0, (tasks["count"] as? Int ?? 0) - (rows.count - left.count))
      object["tasks"] = tasks
      if let data = try? JSONSerialization.data(withJSONObject: object) {
        defaults.set(String(data: data, encoding: .utf8), forKey: snapshotKey)
      }
    }
    announceCommand()
    return .result()
  }
}

// MARK: - Layout helpers

/// How many rows a widget shows in each size before iOS 16, which has no `ViewThatFits` (see [FittingList]): the
/// header and paddings take the rest. Rows that do not fit are summed up as "+N" in place of the last row.
enum RowLimit {
  static func today(_ family: WidgetFamily) -> Int {
    switch family {
    case .systemSmall: return 3
    case .systemMedium: return 4
    default: return 11
    }
  }

  static func tasks(_ family: WidgetFamily) -> Int {
    switch family {
    case .systemSmall: return 4
    case .systemMedium: return 4
    default: return 10
    }
  }

  static func shopping(_ family: WidgetFamily) -> Int {
    switch family {
    case .systemSmall: return 3
    case .systemMedium: return 3
    default: return 8
    }
  }
}

/// The lock-screen sizes (iOS 16), without naming them where they do not exist (iOS 15, macOS).
enum Accessory {
  case circular, rectangular, inline

  init?(_ family: WidgetFamily) {
    #if os(iOS)
      guard #available(iOSApplicationExtension 16.0, *) else { return nil }
      switch family {
      case .accessoryCircular: self = .circular
      case .accessoryRectangular: self = .rectangular
      case .accessoryInline: self = .inline
      default: return nil
      }
    #else
      return nil
    #endif
  }
}

/// The rows that fit in [limit], and how many are left out ("+N" takes the place of the last one).
func fitting(_ rows: [Row], limit: Int, total: Int? = nil) -> (rows: [Row], hidden: Int) {
  let all = total ?? rows.count
  if all <= limit { return (Array(rows.prefix(limit)), 0) }
  let shown = Array(rows.prefix(max(limit - 1, 0)))
  return (shown, all - shown.count)
}

/// As many rows as fit the height left under the header, whatever the size, phone or text size: from iOS 16 the
/// longest list that fits is picked; before that [fallback] rows. "+N" takes the place of the last row when some are
/// left out.
struct FittingList<RowView: View>: View {
  let rows: [Row]
  var total: Int? = nil
  let fallback: Int
  @ViewBuilder let row: (Row) -> RowView

  var body: some View {
    if #available(iOSApplicationExtension 16.0, *) {
      ViewThatFits(in: .vertical) {
        ForEach(Array(stride(from: max(rows.count, 1), through: 1, by: -1)), id: \.self) { limit in
          list(limit: limit)
        }
      }
    } else {
      list(limit: fallback)
    }
  }

  private func list(limit: Int) -> some View {
    let fit = fitting(rows, limit: limit, total: total)
    return VStack(alignment: .leading, spacing: 6) {
      ForEach(fit.rows, id: \.self) { item in row(item) }
      MoreLabel(hidden: fit.hidden, color: Color("InkMuted"))
    }
  }
}

func url(_ link: String?) -> URL? { link.flatMap { URL(string: $0) } }

/// Pinned to the top: content taller than the widget is cut at the bottom, never at the title.
extension View {
  func pinnedTop() -> some View {
    frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
  }
}

struct Placeholder: View {
  let color: Color

  var body: some View {
    Text("Domownik").font(.footnote).foregroundStyle(color)
  }
}

struct MoreLabel: View {
  let hidden: Int
  let color: Color

  var body: some View {
    if hidden > 0 {
      Text("+\(hidden)").font(.caption.bold()).foregroundStyle(color)
    }
  }
}

/// A pill-shaped button that opens the app at [link] (in the small size the whole widget is the button).
struct PillLink: View {
  let label: String
  let link: String?
  let fill: Color
  let ink: Color

  var body: some View {
    let pill = Text(label)
      .font(.footnote.bold())
      .lineLimit(1)
      .frame(maxWidth: .infinity)
      .padding(.vertical, 8)
      .foregroundStyle(ink)
      .background(fill, in: Capsule())
    if let target = url(link) {
      Link(destination: target) { pill }
    } else {
      pill
    }
  }
}

// MARK: - Lista zakupów

struct ShoppingView: View {
  @Environment(\.widgetFamily) private var family
  let entry: Entry

  var body: some View {
    if let shopping = entry.snapshot?.shopping {
      if let accessory = Accessory(family) {
        ShoppingAccessory(shopping: shopping, accessory: accessory)
      } else {
        content(shopping)
          .widgetURL(url(family == .systemSmall && (shopping.count ?? 0) == 0 ? shopping.add?.open : shopping.open))
      }
    } else {
      Placeholder(color: Color("InkMuted"))
    }
  }

  @ViewBuilder private func content(_ shopping: Shopping) -> some View {
    let count = shopping.count ?? 0
    VStack(alignment: .leading, spacing: 6) {
      HStack(alignment: .firstTextBaseline) {
        Text(shopping.title).font(.subheadline.bold()).foregroundStyle(Color("Ink")).lineLimit(1)
        Spacer(minLength: 4)
        if count > 0 {
          Text("\(count)").font(.subheadline.bold()).foregroundStyle(Color("Cobalt"))
        }
        if family != .systemSmall, count > 0, let add = shopping.add, let target = url(add.open) {
          Link(destination: target) {
            Image(systemName: "plus.circle.fill").font(.title3).foregroundStyle(Color("Cobalt"))
          }
          .accessibilityLabel(add.label)
        }
      }
      if count == 0 {
        ShoppingEmptyView(shopping: shopping, small: family == .systemSmall)
      } else {
        FittingList(rows: shopping.rows ?? [], total: count, fallback: RowLimit.shopping(family)) { row in
          ShoppingRowView(row: row)
        }
      }
    }
    .pinnedTop()
  }
}

/// "Wszystko kupione": a tick, the text and a button that opens the list ready to type.
struct ShoppingEmptyView: View {
  let shopping: Shopping
  let small: Bool

  var body: some View {
    VStack(spacing: 8) {
      Spacer(minLength: 0)
      Image(systemName: "checkmark.circle").font(small ? .title2 : .title).foregroundStyle(Color("Sage"))
      Text(shopping.empty).font(.footnote).foregroundStyle(Color("InkMuted")).multilineTextAlignment(.center)
      Spacer(minLength: 0)
      if let add = shopping.add {
        PillLink(label: add.label, link: small ? nil : add.open, fill: Color("Cobalt"), ink: Color("OnCobalt"))
      }
    }
    .frame(maxWidth: .infinity)
  }
}

struct ShoppingRowView: View {
  let row: Row

  var body: some View {
    let label = HStack(spacing: 8) {
      Image(systemName: "square").font(.footnote).foregroundStyle(Color("InkMuted"))
      Text(row.label).font(.footnote).foregroundStyle(Color("Ink")).lineLimit(1)
      Spacer(minLength: 4)
      Text(row.detail).font(.caption).foregroundStyle(Color("InkMuted")).lineLimit(1)
    }
    if #available(iOS 17.0, *), let id = row.id {
      Button(intent: CheckShoppingItemIntent(id: id)) { label }.buttonStyle(.plain)
    } else {
      label
    }
  }
}

@available(iOSApplicationExtension 16.0, *)
struct ShoppingAccessoryCircle: View {
  let count: Int

  var body: some View {
    ZStack {
      AccessoryWidgetBackground()
      VStack(spacing: 0) {
        Image(systemName: count == 0 ? "checkmark" : "cart").font(.caption)
        if count > 0 { Text("\(count)").font(.title3.bold()) }
      }
    }
  }
}

struct ShoppingAccessory: View {
  let shopping: Shopping
  let accessory: Accessory

  var body: some View {
    let count = shopping.count ?? 0
    Group {
      switch accessory {
      case .circular:
        if #available(iOSApplicationExtension 16.0, *) { ShoppingAccessoryCircle(count: count) }
      case .rectangular:
        VStack(alignment: .leading, spacing: 1) {
          Text(count > 0 ? "\(shopping.title) · \(count)" : shopping.title).font(.headline).lineLimit(1)
          if count == 0 {
            Text(shopping.empty).font(.caption).lineLimit(1)
          }
          ForEach((shopping.rows ?? []).prefix(2), id: \.self) { row in
            Text(row.label).font(.caption).lineLimit(1)
          }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
      case .inline:
        Text(count > 0 ? "\(shopping.title): \(count)" : shopping.empty)
      }
    }
    .widgetURL(url(shopping.open))
  }
}

// MARK: - Dziś

struct TodayView: View {
  @Environment(\.widgetFamily) private var family
  let entry: Entry

  var body: some View {
    if let today = entry.snapshot?.today {
      content(today).widgetURL(url(today.open))
    } else {
      Placeholder(color: Color("InkMuted"))
    }
  }

  private func content(_ today: Today) -> some View {
    VStack(alignment: .leading, spacing: 6) {
      HStack(alignment: .firstTextBaseline, spacing: 6) {
        Text(today.title).font(.subheadline.bold()).foregroundStyle(Color("Cobalt"))
        if family != .systemSmall, let date = today.date {
          Text(date).font(.caption).foregroundStyle(Color("InkMuted")).lineLimit(1)
        }
      }
      let rows = today.rows ?? []
      if rows.isEmpty {
        Spacer(minLength: 0)
        Text(today.empty).font(.headline).foregroundStyle(Color("Ink"))
        if let next = today.next, !next.isEmpty {
          Text(next).font(.footnote).foregroundStyle(Color("InkMuted")).lineLimit(2)
        }
        Spacer(minLength: 0)
      } else {
        FittingList(rows: rows, fallback: RowLimit.today(family)) { row in
          if family == .systemSmall {
            TodayRowView(row: row, compact: true)
          } else if let target = url(row.open) {
            Link(destination: target) { TodayRowView(row: row, compact: false) }
          } else {
            TodayRowView(row: row, compact: false)
          }
        }
      }
    }
    .pinnedTop()
  }
}

struct TodayRowView: View {
  let row: Row
  let compact: Bool

  private var dot: Color {
    switch row.kind ?? "" {
    case "supply": return Color("Sage")
    case "deadline": return Color("Mustard")
    default: return Color("Cobalt")
    }
  }

  var body: some View {
    HStack(spacing: 8) {
      Circle().fill(dot).frame(width: 6, height: 6)
      Text(row.label).font(.footnote).foregroundStyle(Color("Ink")).lineLimit(1)
      if !compact {
        Spacer(minLength: 4)
        Text(row.detail)
          .font(.caption)
          .foregroundStyle(Color(row.urgent == true ? "Danger" : "InkMuted"))
          .lineLimit(1)
      }
    }
  }
}

// MARK: - Terminy

struct DeadlinesView: View {
  @Environment(\.widgetFamily) private var family
  let entry: Entry

  var body: some View {
    if let deadlines = entry.snapshot?.deadlines {
      Group {
        if let accessory = Accessory(family) {
          DeadlinesAccessory(deadlines: deadlines, accessory: accessory)
        } else if family == .systemSmall {
          CountdownView(deadlines: deadlines).pinnedTop()
        } else {
          HStack(alignment: .top, spacing: 16) {
            CountdownView(deadlines: deadlines).frame(maxWidth: 130, alignment: .leading)
            DeadlineListView(deadlines: deadlines)
          }
          .pinnedTop()
        }
      }
      .widgetURL(url(deadlines.open))
    } else {
      Placeholder(color: Color("OnMustardSoft"))
    }
  }
}

/// The nearest deadline: a big number of days, its unit and the title.
struct CountdownView: View {
  @Environment(\.widgetFamily) private var family
  let deadlines: Deadlines

  var body: some View {
    VStack(alignment: .leading, spacing: 2) {
      Text(deadlines.title).font(.caption.bold()).foregroundStyle(Color("OnMustardSoft")).lineLimit(1)
      if let nearest = deadlines.nearest {
        Spacer(minLength: 0)
        Text(nearest.value)
          .font(.system(size: 40, weight: .bold, design: .rounded))
          .minimumScaleFactor(0.5)
          .lineLimit(1)
          .foregroundStyle(Color(nearest.urgent == true ? "Danger" : "OnMustardSoft"))
        if !nearest.unit.isEmpty {
          Text(nearest.unit).font(.caption).foregroundStyle(Color("OnMustardSoft")).lineLimit(1)
        }
        Text(nearest.label).font(.footnote.bold()).foregroundStyle(Color("OnMustardSoft")).lineLimit(2)
        if family == .systemSmall, let more = deadlines.more, !more.isEmpty {
          Text(more).font(.caption).foregroundStyle(Color("OnMustardSoft").opacity(0.8)).lineLimit(1)
        }
      } else {
        Spacer(minLength: 0)
        Text(deadlines.empty ?? "").font(.footnote).foregroundStyle(Color("OnMustardSoft"))
        Spacer(minLength: 0)
      }
    }
  }
}

/// The deadlines after the nearest one.
struct DeadlineListView: View {
  let deadlines: Deadlines

  var body: some View {
    VStack(alignment: .leading, spacing: 8) {
      ForEach((deadlines.rows ?? []).prefix(3), id: \.self) { row in
        VStack(alignment: .leading, spacing: 0) {
          Text(row.label).font(.footnote).foregroundStyle(Color("OnMustardSoft")).lineLimit(1)
          Text(row.detail)
            .font(.caption)
            .foregroundStyle(Color(row.urgent == true ? "Danger" : "OnMustardSoft").opacity(0.85))
            .lineLimit(1)
        }
      }
    }
    .padding(.top, 18)
    .frame(maxWidth: .infinity, alignment: .leading)
  }
}

@available(iOSApplicationExtension 16.0, *)
struct CountdownCircle: View {
  let nearest: Countdown

  var body: some View {
    ZStack {
      AccessoryWidgetBackground()
      VStack(spacing: -2) {
        Text(nearest.value).font(.title3.bold()).minimumScaleFactor(0.5).lineLimit(1)
        Text(nearest.unit).font(.system(size: 9)).lineLimit(1)
      }
      .padding(4)
    }
  }
}

struct DeadlinesAccessory: View {
  let deadlines: Deadlines
  let accessory: Accessory

  var body: some View {
    switch accessory {
    case .circular:
      if #available(iOSApplicationExtension 16.0, *) {
        if let nearest = deadlines.nearest { CountdownCircle(nearest: nearest) }
      }
    case .rectangular:
      VStack(alignment: .leading, spacing: 1) {
        if let nearest = deadlines.nearest {
          Text(nearest.label).font(.headline).lineLimit(1)
          Text(nearest.detail).font(.caption).lineLimit(1)
          if let next = deadlines.rows?.first {
            Text("\(next.label) · \(next.detail)").font(.caption).lineLimit(1)
          }
        } else {
          Text(deadlines.title).font(.headline).lineLimit(1)
          Text(deadlines.empty ?? "").font(.caption).lineLimit(1)
        }
      }
      .frame(maxWidth: .infinity, alignment: .leading)
    case .inline:
      if let nearest = deadlines.nearest {
        Text("\(nearest.label) \(nearest.detail)")
      } else {
        Text(deadlines.empty ?? deadlines.title)
      }
    }
  }
}

// MARK: - Saldo

struct BalanceView: View {
  let entry: Entry

  var body: some View {
    if let snapshot = entry.snapshot {
      VStack(alignment: .leading, spacing: 4) {
        Text(snapshot.balance.title).font(.caption).foregroundStyle(Color("OnCobaltSoft")).lineLimit(1)
        Spacer(minLength: 0)
        if snapshot.balance.settled == true {
          // Settled: a tick and the words, no "0,00 zł" saying the same thing again.
          Image(systemName: "checkmark.circle.fill").font(.title2).foregroundStyle(Color("Cobalt"))
          Text(snapshot.balance.label)
            .font(.footnote.bold())
            .foregroundStyle(Color("OnCobaltSoft"))
            .lineLimit(2)
        } else {
          Text(snapshot.balance.label)
            .font(.footnote.bold())
            .foregroundStyle(Color("OnCobaltSoft"))
            .lineLimit(1)
          Text(snapshot.balance.amount)
            .font(.title2.bold())
            .minimumScaleFactor(0.6)
            .lineLimit(1)
            .foregroundStyle(Color("Cobalt"))
        }
        Spacer(minLength: 0)
        PillLink(
          label: snapshot.expense.label,
          link: snapshot.expense.open,
          fill: Color("Cobalt"),
          ink: Color("OnCobalt")
        )
      }
      .pinnedTop()
      .widgetURL(url(snapshot.balance.open))
    } else {
      Placeholder(color: Color("OnCobaltSoft"))
    }
  }
}

// MARK: - Widgets

/// The container background on iOS 17; before that a padded background, none on the lock screen.
struct WidgetBackground: ViewModifier {
  @Environment(\.widgetFamily) private var family
  let color: Color

  @ViewBuilder func body(content: Content) -> some View {
    if #available(iOSApplicationExtension 17.0, *) {
      content.containerBackground(color, for: .widget)
    } else if Accessory(family) != nil {
      content
    } else {
      content.padding().background(color)
    }
  }
}

extension View {
  func widgetBackground(_ color: Color) -> some View { modifier(WidgetBackground(color: color)) }
}

enum Families {
  static var shopping: [WidgetFamily] {
    #if os(iOS)
      if #available(iOSApplicationExtension 16.0, *) {
        return [.systemSmall, .systemMedium, .systemLarge, .accessoryCircular, .accessoryRectangular, .accessoryInline]
      }
    #endif
    return [.systemSmall, .systemMedium, .systemLarge]
  }

  static var deadlines: [WidgetFamily] {
    #if os(iOS)
      if #available(iOSApplicationExtension 16.0, *) {
        return [.systemSmall, .systemMedium, .accessoryCircular, .accessoryRectangular, .accessoryInline]
      }
    #endif
    return [.systemSmall, .systemMedium]
  }
}

// MARK: - Zadania

/// My and shared tasks still to do, overdue first; a tap on a row ticks it off.
struct TasksView: View {
  @Environment(\.widgetFamily) private var family
  let entry: Entry

  var body: some View {
    if let tasks = entry.snapshot?.tasks {
      content(tasks).widgetURL(url(tasks.open))
    } else {
      Placeholder(color: Color("InkMuted"))
    }
  }

  @ViewBuilder private func content(_ tasks: Tasks) -> some View {
    let count = tasks.count ?? 0
    VStack(alignment: .leading, spacing: 6) {
      HStack(alignment: .firstTextBaseline) {
        Text(tasks.title).font(.subheadline.bold()).foregroundStyle(Color("Ink")).lineLimit(1)
        Spacer(minLength: 4)
        if count > 0 {
          Text("\(count)").font(.subheadline.bold()).foregroundStyle(Color("Cobalt"))
        }
      }
      if count == 0 {
        VStack(spacing: 8) {
          Spacer(minLength: 0)
          Image(systemName: "checkmark.circle").font(.title2).foregroundStyle(Color("Sage"))
          Text(tasks.empty).font(.footnote).foregroundStyle(Color("InkMuted")).multilineTextAlignment(.center)
          Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity)
      } else {
        FittingList(rows: tasks.rows ?? [], total: count, fallback: RowLimit.tasks(family)) { row in
          TaskRowView(row: row)
        }
      }
    }
    .pinnedTop()
  }
}

struct TaskRowView: View {
  let row: Row

  var body: some View {
    let label = HStack(spacing: 8) {
      Image(systemName: "circle").font(.footnote).foregroundStyle(Color("InkMuted"))
      Text(row.label).font(.footnote).foregroundStyle(Color("Ink")).lineLimit(1)
      Spacer(minLength: 4)
      Text(row.detail).font(.caption)
        .foregroundStyle(row.urgent == true ? Color("Danger") : Color("InkMuted"))
        .lineLimit(1)
    }
    if #available(iOS 17.0, *), let id = row.id {
      Button(intent: CompleteTaskIntent(id: id)) { label }.buttonStyle(.plain)
    } else {
      label
    }
  }
}

struct TasksWidget: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: "TasksWidget", provider: Provider()) { entry in
      TasksView(entry: entry).widgetBackground(Color("Surface"))
    }
    .configurationDisplayName("Zadania")
    .description("Twoje i wspólne zadania z odhaczaniem. Zadania bez terminu: w ustawieniach aplikacji.")
    .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
  }
}

struct ShoppingWidget: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: "ShoppingWidget", provider: Provider()) { entry in
      ShoppingView(entry: entry).widgetBackground(Color("Surface"))
    }
    .configurationDisplayName("Lista zakupów")
    .description("Lista zakupów z odhaczaniem. Na ekranie blokady: ile zostało do kupienia.")
    .supportedFamilies(Families.shopping)
  }
}

struct TodayWidget: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: "TodayWidget", provider: Provider()) { entry in
      TodayView(entry: entry).widgetBackground(Color("Surface"))
    }
    .configurationDisplayName("Dziś")
    .description("Zadania na dziś, a do tego wykupy sprzętu i terminy z najbliższego tygodnia.")
    .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
  }
}

struct DeadlinesWidget: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: "DeadlinesWidget", provider: Provider()) { entry in
      DeadlinesView(entry: entry).widgetBackground(Color("MustardSoft"))
    }
    .configurationDisplayName("Terminy")
    .description("Ile dni zostało do najbliższego terminu z sejfu.")
    .supportedFamilies(Families.deadlines)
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
    TasksWidget()
    DeadlinesWidget()
    BalanceWidget()
  }
}
