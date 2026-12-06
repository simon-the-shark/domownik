import "package:domownik_client/domownik_client.dart";

import "../../../utils/fold_text.dart";

/// What a photo of a document (a policy, a technical inspection, an ID, an invoice) tells about its deadline.
typedef DocumentScan = ({DeadlineType? type, DateTime? due});

const _types = [
  (DeadlineType.carInspection, ["badanie techniczne", "przeglad", "stacja kontroli"]),
  (DeadlineType.carInsurance, ["polisa", "ubezpieczen", "oc ", " ac ", "assistance"]),
  (DeadlineType.passport, ["paszport", "passport"]),
  (DeadlineType.idCard, ["dowod osobisty", "identity card"]),
  (DeadlineType.drivingLicence, ["prawo jazdy", "driving licence"]),
  (DeadlineType.warranty, ["gwarancj", "karta gwarancyjna"]),
  (DeadlineType.lease, ["umowa najmu", "najem"]),
  (DeadlineType.invoice, ["faktura", "termin platnosci", "do zaplaty"]),
];

final _plDate = RegExp(r"(\d{1,2})[-./](\d{1,2})[-./](20\d{2})");
final _isoDate = RegExp(r"(20\d{2})[-./](\d{1,2})[-./](\d{1,2})");

/// The type from the first matching keywords, and the latest date on the page: a policy or an ID lists its start
/// (or issue) date before its end, and the end is the deadline.
DocumentScan parseDocument(String text) {
  final folded = " ${foldText(text)} ";
  final type = _types.where((entry) => entry.$2.any(folded.contains)).map((entry) => entry.$1).firstOrNull;
  final dates = [
    for (final match in _plDate.allMatches(text))
      ?_valid(int.parse(match.group(3)!), int.parse(match.group(2)!), int.parse(match.group(1)!)),
    for (final match in _isoDate.allMatches(text))
      ?_valid(int.parse(match.group(1)!), int.parse(match.group(2)!), int.parse(match.group(3)!)),
  ]..sort();
  return (type: type, due: dates.lastOrNull);
}

DateTime? _valid(int year, int month, int day) {
  final date = DateTime(year, month, day);
  return date.month == month && date.day == day ? date : null;
}
