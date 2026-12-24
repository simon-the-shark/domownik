import "dart:async";
import "dart:convert";
import "dart:io";

import "package:domownik_server/src/medicine/medicine_registry.dart";
import "package:test/test.dart";

const _xml = '''
<produktyLecznicze xmlns="http://rejestry.ezdrowie.gov.pl/rpl/eksport-danych-v6.0.0" stanNaDzien="2026-12-10">
  <produktLeczniczy nazwaProduktu="Apap" nazwaPowszechnieStosowana="Paracetamolum" moc="500 mg"
      nazwaPostaciFarmaceutycznej="tabletki powlekane" id="1">
    <substancjeCzynne>
      <substancjaCzynna nazwaSubstancji="Paracetamolum" iloscSubstancji="500" />
    </substancjeCzynne>
    <opakowania>
      <opakowanie kodGTIN="05909990022994" kategoriaDostepnosci="OTC" skasowane="false" id="11">
        <jednostkiOpakowania>
          <jednostkaOpakowania liczbaOpakowan="1" rodzajOpakowania="blister" pojemnosc="24" jednostkaPojemnosci="tabl." />
        </jednostkiOpakowania>
      </opakowanie>
      <opakowanie kodGTIN="05909990023007" skasowane="true" id="12" />
    </opakowania>
  </produktLeczniczy>
  <produktLeczniczy nazwaProduktu="Duo" moc="5 mg + 10 mg" id="2">
    <substancjeCzynne>
      <substancjaCzynna nazwaSubstancji="Amlodipinum" />
      <substancjaCzynna nazwaSubstancji="Atorvastatinum" />
    </substancjeCzynne>
    <opakowania>
      <opakowanie kodGTIN="05909991111111" skasowane="false" id="21">
        <jednostkiOpakowania>
          <jednostkaOpakowania liczbaOpakowan="2" rodzajOpakowania="butelka" pojemnosc="10" jednostkaPojemnosci="ml" />
        </jednostkiOpakowania>
        <zgodyPrezesa>
          <zgodaPrezesa>
            <GTINZagraniczne><GTINZagraniczny numer="4001234567890" /></GTINZagraniczne>
          </zgodaPrezesa>
        </zgodyPrezesa>
      </opakowanie>
    </opakowania>
  </produktLeczniczy>
  <produktLeczniczy nazwaProduktu="Apap Stary" id="3">
    <opakowania>
      <opakowanie kodGTIN="05909990022994" skasowane="true" id="31" />
    </opakowania>
  </produktLeczniczy>
</produktyLecznicze>''';

void main() {
  test("normalizeGtin pads an EAN-13 to 14 digits and refuses anything else", () {
    expect(normalizeGtin("5909990022994"), "05909990022994");
    expect(normalizeGtin(" 05909990022994 "), "05909990022994");
    expect(normalizeGtin("59099900"), "00000059099900");
    expect(normalizeGtin("abc"), isNull);
    expect(normalizeGtin("059099900229941"), isNull);
  });

  test("parseMedicineRegistry maps each package's code to its product", () async {
    // Split mid-tag: the register arrives in chunks.
    final packs = await parseMedicineRegistry(Stream.fromIterable([_xml.substring(0, 700), _xml.substring(700)]));

    final apap = packs["05909990022994"]!;
    expect(apap.name, "Apap", reason: "a removed package does not replace a current one");
    expect(apap.substance, "Paracetamolum");
    expect(apap.strength, "500 mg");
    expect(apap.form, "tabletki powlekane");
    expect(apap.contents, "24 tabl.");

    expect(packs["05909990023007"]!.contents, isNull);

    final duo = packs["05909991111111"]!;
    expect(duo.substance, "Amlodipinum + Atorvastatinum");
    expect(duo.contents, "2 × 10 ml");
    expect(packs["04001234567890"]!.name, "Duo", reason: "a parallel import's foreign code finds the same package");
  });

  test("packUnitText falls back to the kind of container", () {
    expect(packUnitText({"rodzajOpakowania": "tuba"}), "tuba");
    expect(packUnitText({}), isNull);
  });

  test("a page that is no register keeps the packages from before", () async {
    var body = _xml;
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    server.listen((request) {
      request.response.add(utf8.encode(body));
      unawaited(request.response.close());
    });
    final failed = Completer<void>();
    final registry =
        MedicineRegistry(
            source: Uri.parse("http://${server.address.host}:${server.port}/"),
            refreshAfter: Duration.zero,
          )
          ..onFailure = (_, _) {
            if (!failed.isCompleted) failed.complete();
          };
    expect((await registry.find("5909990022994"))?.name, "Apap");

    body = "<html><body>Przerwa techniczna</body></html>";
    await registry.find("5909990022994");
    await failed.future;
    expect((await registry.find("5909990022994"))?.name, "Apap");
  });
}
