import "package:domownik_server/src/core/html_text.dart";
import "package:test/test.dart";

void main() {
  test("replaceTags tells opening tags from closing ones and keeps a lone <", () {
    expect(replaceTags("<P class='a'>x</p><br/>1 < 2", (name) => "[$name]"), "[p]x[/p][br]1 < 2");
    expect(replaceTags("<!-- c -->a", (name) => "[$name]"), "[]a");
  });

  test("htmlElements gives the tag with its attributes and the content", () {
    expect(htmlElements('<title>a</title><TITLE lang="pl">b</TITLE >', "title").toList(), [
      (tag: "<title>", content: "a"),
      (tag: '<TITLE lang="pl">', content: "b"),
    ]);
    expect(htmlElements('<meta a="1"><meta b="2"/><metadata>', "meta").toList(), [
      (tag: '<meta a="1">', content: null),
      (tag: '<meta b="2"/>', content: null),
    ]);
  });

  test("removeElements leaves out the content, not elements whose name only starts the same", () {
    expect(removeElements("<head><style>x</style></head><header>a</header>", "head"), " <header>a</header>");
    expect(removeElements("a<style>b", "style"), "a<style>b");
  });

  test("a page made of tags that never end is read at once", () {
    final watch = Stopwatch()..start();
    for (final piece in ["<", "<style>", "<style ", "</style", "<style></"]) {
      final html = piece * 300000;
      replaceTags(html, (_) => "");
      removeElements(html, "style");
      htmlElements(html, "style").length;
    }
    expect(watch.elapsed, lessThan(const Duration(seconds: 20)));
  }, timeout: const Timeout(Duration(minutes: 1)));
}
