import "tomojdom_tree.dart";

// What the client reads. The field positions come from the panels of the ToMojDom web app.

typedef TomojdomCommunity = ({int id, String name, int? currentYear, int? firstYear});

typedef TomojdomPerson = ({String name, List<TomojdomCommunity> communities});

/// WmsOsoby: the person ([?, name, user number, …]) with their communities ([WId, name, current year, first year,
/// flags, member of the community]).
TomojdomPerson parsePerson(List<DataNode> root) {
  final person = root.firstOrNull;
  if (person == null) return (name: "", communities: const []);
  return (
    name: person.text(1) ?? "",
    communities: [
      for (final community in person.children)
        if (community.integer(0) case final id?)
          (
            id: id,
            name: community.text(1) ?? "$id",
            currentYear: community.integer(2),
            firstYear: community.integer(3),
          ),
    ],
  );
}

typedef TomojdomDue = ({int amount, DateTime? dueOn});

typedef TomojdomAccountBalance = ({
  String key,
  String? bankAccount,
  int balance,
  int upcoming,
  DateTime? lastPaymentOn,
  List<String> titles,
  DateTime? lastStatementOn,
  List<TomojdomDue> dues,
});

/// Rozliczenia: a total node ([today, upcoming, can pay online]) with one node per settlement account ([IBAN, id,
/// today, upcoming, last payment, titles, last statement]), each with its coming dues ([amount, date]).
List<TomojdomAccountBalance> parseBalances(List<DataNode> root) => [
  for (final total in root)
    for (final account in total.children)
      (
        key: "${account[1] ?? account.key}",
        bankAccount: account.text(0)?.replaceAll(RegExp(r"\s"), ""),
        balance: account.grosze(2),
        upcoming: account.grosze(3),
        lastPaymentOn: parseDay(account[4]),
        titles: [for (final title in account[5] is List ? account[5]! as List : const []) ?"$title".trim().nullIfEmpty],
        lastStatementOn: parseDay(account[6]),
        dues: [for (final due in account.children) (amount: due.grosze(0), dueOn: parseDay(due[1]))],
      ),
];

typedef TomojdomCurrentCharge = ({DateTime? validFrom, List<({String name, int amount})> parts});

/// ObciazeniaBiezace: one node per charge notice ([valid from, id]) with its parts ([?, name, amount]).
List<TomojdomCurrentCharge> parseCurrentCharges(List<DataNode> root) => [
  for (final notice in root)
    (
      validFrom: parseDay(notice[0]),
      parts: [for (final part in notice.children) (name: part.text(1) ?? "", amount: part.grosze(2))],
    ),
];

typedef TomojdomLedgerLine = ({String title, int amount, String? note});

typedef TomojdomLedgerMonth = ({
  /// Null for the opening balance.
  DateTime? month,
  int opening,
  List<TomojdomLedgerLine> charges,
  List<({DateTime? from, DateTime? to, int amount})> interest,
  List<({DateTime? on, int amount})> payments,
  int other,
  List<({String title, int balance})> settlements,
});

/// RozliczeniaSzczegolowe: one node per month ([month, charges, interest, payments, other, settlements, opening]).
/// Charges [?, name, amount (+ charge / - refund), …, note]; interest [?, from, to (exclusive), amount]; payments
/// [day, amount (+ payment / - refund)]; settlements [?, name, ?, ?, result (+ overpaid / - underpaid)].
List<TomojdomLedgerMonth> parseLedger(List<DataNode> root) {
  List<List<Object?>> rows(DataNode node, int i) => [
    for (final row in node[i] is List ? node[i]! as List : const [])
      if (row is List) row,
  ];
  Object? at(List<Object?> row, int i) => i < row.length ? row[i] : null;
  return [
    for (final month in root)
      (
        month: parseDay(month[0]),
        opening: month.grosze(6),
        charges: [
          for (final row in rows(month, 1))
            (
              title: "${at(row, 1) ?? ""}".trim(),
              amount: toGrosze(at(row, 2)),
              note: "${at(row, 5) ?? ""}".trim().nullIfEmpty,
            ),
        ],
        interest: [
          for (final row in rows(month, 2))
            (from: parseDay(at(row, 1)), to: parseDay(at(row, 2)), amount: toGrosze(at(row, 3))),
        ],
        payments: [for (final row in rows(month, 3)) (on: parseDay(at(row, 0)), amount: toGrosze(at(row, 1)))],
        other: month.grosze(4),
        settlements: [
          for (final row in rows(month, 5)) (title: "${at(row, 1) ?? ""}".trim(), balance: toGrosze(at(row, 4))),
        ],
      ),
  ];
}

typedef TomojdomMeeting = ({String key, String title, DateTime? startsAt, String? place, String? link});

/// ZebraniaNadchodzace: [?, title, date-time, place, meeting link, materials link].
List<TomojdomMeeting> parseMeetings(List<DataNode> root) => [
  for (final meeting in root)
    (
      key: meeting.key,
      title: meeting.text(1) ?? "",
      startsAt: parseWarsawTime(meeting[2]),
      place: meeting.text(3),
      link: meeting.text(4) ?? meeting.text(5),
    ),
];

typedef TomojdomResolution = ({String key, String title});

/// UchwalyDostepne: [?, title, …].
List<TomojdomResolution> parseResolutions(List<DataNode> root) => [
  for (final resolution in root) (key: resolution.key, title: resolution.text(1) ?? ""),
];

typedef TomojdomAnnouncement = ({String key, String title, String? body, DateTime? on, String? link});

/// FirmaKomunikaty: plain JSON [?, manager name, description, website, logo, posts [date, title, body, link]].
List<TomojdomAnnouncement> parseAnnouncements(Object? json) {
  if (json is! List || json.length < 6 || json[5] is! List) return const [];
  return [
    for (final post in json[5] as List)
      if (post is List && post.length > 1)
        (
          key: "${post[0]}|${post[1]}",
          title: "${post[1]}".trim(),
          body: post.length > 2 ? "${post[2] ?? ""}".trim().nullIfEmpty : null,
          on: parseDay(post[0]),
          link: post.length > 3 ? "${post[3] ?? ""}".trim().nullIfEmpty : null,
        ),
  ];
}

extension on String {
  String? get nullIfEmpty => isEmpty ? null : this;
}
