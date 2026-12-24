import "package:domownik/utils/product_key.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  test("forms of one word share a key", () {
    const same = [
      ["cebula", "cebule", "cebuli", "Cebulę"],
      ["mąka", "mąki", "mąkę"],
      ["jajko", "jajka", "jajek"],
      ["czosnek", "czosnku"],
      ["cukier", "cukru"],
      ["marchew", "marchwi"],
      ["sól", "soli"],
      ["miód", "miodu"],
      ["pomidor", "pomidory", "pomidorów"],
      ["ziemniaki", "ziemniaków"],
      ["cukinia", "cukinii", "cukinie"],
      ["jabłko", "jabłka", "jabłek"],
      ["ogórek", "ogórki"],
      ["pierś", "piersi"],
      ["por", "pora", "pory"],
      ["mleko", "mleka"],
      ["ryż", "ryżu"],
      ["lód", "lodu"],
    ];
    for (final words in same) {
      expect(words.map(productNameKey).toSet(), hasLength(1), reason: "$words");
    }
  });

  test("different products keep their own keys", () {
    const different = [
      ["cukier", "cukinia", "cukierki"],
      ["oliwa", "oliwki"],
      ["pieczywo", "pieczarki"],
      ["mąka", "mak"],
      ["lody", "lód", "lodu"],
      ["ser", "serek", "serwetki"],
      ["sok", "sos", "sól", "soja"],
      ["fasola", "fasolka"],
      ["wino", "winogrona"],
      ["masło", "maślanka"],
      ["papryka", "papier"],
      ["koper", "koperek"],
      ["ser żółty", "ser biały", "ser"],
      ["mleko 2%", "mleko 3,2%"],
    ];
    for (final names in different) {
      final keys = names.map(productNameKey).toList();
      if (names.contains("lód")) {
        expect(keys[0], isNot(keys[1]));
        expect(keys[0], isNot(keys[2]));
      } else {
        expect(keys.toSet(), hasLength(names.length), reason: "$names → $keys");
      }
    }
  });
}
