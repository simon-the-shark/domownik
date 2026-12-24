import "dart:async";
import "dart:convert";
import "dart:io";

import "package:xml/xml_events.dart";

import "../generated/protocol.dart";

/// The Polish register of medicinal products (Rejestr Produktów Leczniczych, published daily by Centrum e-Zdrowia),
/// kept in memory as a map from a package's GTIN to the product. Downloaded on first use and again once a day; a
/// lookup during a refresh uses the previous day's register.
class MedicineRegistry {
  MedicineRegistry({Uri? source, this.refreshAfter = const Duration(days: 1)}) : source = source ?? defaultSource;

  /// The whole register in the XML format 6.0.0 (schema next to it: xml-schema-definition.xsd).
  static final defaultSource = Uri.parse(
    "https://rejestry.ezdrowie.gov.pl/api/rpl/medicinal-products/public-pl-report/6.0.0/overall.xml",
  );

  /// The one register of this server.
  static final instance = MedicineRegistry();

  final Uri source;
  final Duration refreshAfter;

  static const _timeout = Duration(minutes: 2);

  /// Told why a download failed: callers only learn that the register is unreachable, and not even that while the
  /// previous one still answers. Set in `server.dart`, where it goes to the log.
  void Function(Object error, StackTrace stackTrace)? onFailure;

  Map<String, MedicinePack>? _packs;
  DateTime? _loadedAt;
  Future<Map<String, MedicinePack>>? _loading;

  /// The package with this barcode (an EAN-13 or a GTIN-14), or null when the register has none. Throws
  /// [WebFetchException] unreachable when the register could not be downloaded.
  Future<MedicinePack?> find(String code) async {
    final gtin = normalizeGtin(code);
    if (gtin == null) return null;
    return (await packs())[gtin];
  }

  /// Downloads the register unless it is there already, without waiting for it: see [onFailure].
  void preload() => unawaited(packs().then((_) {}, onError: (_) {}));

  /// The register, downloading it when missing or a day old (then the old one answers until the new one is in).
  Future<Map<String, MedicinePack>> packs() async {
    final packs = _packs;
    final loadedAt = _loadedAt;
    if (packs != null && loadedAt != null) {
      if (DateTime.now().difference(loadedAt) > refreshAfter) unawaited(_load().then((_) {}, onError: (_) {}));
      return packs;
    }
    return _load();
  }

  Future<Map<String, MedicinePack>> _load() => _loading ??= () async {
    try {
      final packs = await parseMedicineRegistry(_download());
      // A maintenance page, or a new format: the register from before is better than an empty one.
      if (packs.isEmpty) throw const FormatException("No packages in the register");
      _packs = packs;
      _loadedAt = DateTime.now();
      return packs;
    } on Object catch (error, stackTrace) {
      onFailure?.call(error, stackTrace);
      throw WebFetchException(reason: WebFetchError.unreachable);
    } finally {
      _loading = null;
    }
  }();

  Stream<String> _download() async* {
    final client = HttpClient()..connectionTimeout = _timeout;
    try {
      final request = await client.getUrl(source).timeout(_timeout);
      final response = await request.close().timeout(_timeout);
      if (response.statusCode != HttpStatus.ok) throw WebFetchException(reason: WebFetchError.unreachable);
      yield* response.timeout(_timeout).cast<List<int>>().transform(utf8.decoder);
    } finally {
      client.close(force: true);
    }
  }
}

/// [code] as a 14-digit GTIN (an EAN-13 gets a leading zero), or null when it is not a GTIN.
String? normalizeGtin(String code) {
  final digits = code.trim();
  if (!RegExp(r"^\d{8,14}$").hasMatch(digits)) return null;
  return digits.padLeft(14, "0");
}

/// Reads the register's XML (format 6.0.0) into a map from GTIN to package. A package removed from the register
/// (`skasowane`) is kept only when no current one has the same code. Foreign codes of parallel imports
/// (`GTINZagraniczny`) point to the same package.
Future<Map<String, MedicinePack>> parseMedicineRegistry(Stream<String> xml) async {
  final packs = <String, MedicinePack>{};
  final removed = <String>{};

  Map<String, String>? product;
  final substances = <String>[];
  String? gtin;
  var packRemoved = false;
  final units = <String>[];
  final foreign = <String>[];

  String? attribute(Map<String, String> attributes, String name) {
    final value = attributes[name]?.trim();
    return value == null || value.isEmpty ? null : value;
  }

  void addPack(Map<String, String> product) {
    final name = attribute(product, "nazwaProduktu");
    if (name == null) return;
    for (final code in [?gtin, ...foreign]) {
      final key = normalizeGtin(code);
      if (key == null) continue;
      if (packs.containsKey(key) && (packRemoved || !removed.contains(key))) continue;
      packs[key] = MedicinePack(
        gtin: key,
        name: name,
        substance: substances.isEmpty ? attribute(product, "nazwaPowszechnieStosowana") : substances.join(" + "),
        strength: attribute(product, "moc"),
        form: attribute(product, "nazwaPostaciFarmaceutycznej"),
        contents: units.isEmpty ? null : units.join(", "),
      );
      if (packRemoved) {
        removed.add(key);
      } else {
        removed.remove(key);
      }
    }
  }

  await for (final events in xml.toXmlEvents()) {
    for (final event in events) {
      switch (event) {
        case XmlStartElementEvent(localName: "produktLeczniczy", :final attributes):
          product = {for (final a in attributes) a.localName: a.value};
          substances.clear();
        case XmlStartElementEvent(localName: "substancjaCzynna", :final attributes) when product != null:
          final values = {for (final a in attributes) a.localName: a.value};
          if (attribute(values, "nazwaSubstancji") case final name?) substances.add(name);
        case XmlStartElementEvent(localName: "opakowanie", :final attributes, :final isSelfClosing)
            when product != null:
          final values = {for (final a in attributes) a.localName: a.value};
          gtin = attribute(values, "kodGTIN");
          packRemoved = attribute(values, "skasowane")?.toLowerCase() == "true";
          units.clear();
          foreign.clear();
          // A self-closing package has no units nor foreign codes: it is complete at its start tag.
          if (isSelfClosing) addPack(product);
        case XmlStartElementEvent(localName: "jednostkaOpakowania", :final attributes) when product != null:
          final values = {for (final a in attributes) a.localName: a.value};
          if (packUnitText(values) case final text?) units.add(text);
        case XmlStartElementEvent(localName: "GTINZagraniczny", :final attributes) when product != null:
          final values = {for (final a in attributes) a.localName: a.value};
          if (attribute(values, "numer") case final code?) foreign.add(code);
        case XmlEndElementEvent(localName: "opakowanie") when product != null:
          addPack(product);
        case XmlEndElementEvent(localName: "produktLeczniczy"):
          product = null;
        default:
      }
    }
  }
  return packs;
}

/// One unit of a package as text: "28 tabl.", "2 × 10 ml" (two of them), or null when it says nothing.
String? packUnitText(Map<String, String> unit) {
  String? value(String name) {
    final text = unit[name]?.trim();
    return text == null || text.isEmpty ? null : text;
  }

  final amount = [?value("pojemnosc"), ?value("jednostkaPojemnosci")].join(" ");
  final kind = value("rodzajOpakowania");
  final text = amount.isNotEmpty ? amount : kind;
  if (text == null) return null;
  final count = int.tryParse(value("liczbaOpakowan") ?? "");
  return count != null && count > 1 ? "$count × $text" : text;
}
