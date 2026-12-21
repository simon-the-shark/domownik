/// A trimmed Diabetyk24 order history page with made-up orders, in the shop's markup (Sylius + Bootstrap).
String diabetyk24OrdersPage({bool signedIn = true}) =>
    """
<!DOCTYPE html>
<html lang="pl">
<body>
<div class="account-main-menu">
  <nav>
    <a href="/account/orders-history" class=" active ">Historia zamówień</a>
    ${signedIn ? '<a href="/logout">Wyloguj się</a>' : ""}
  </nav>
</div>
<turbo-frame id="frame-1">
  <h3 class="mb-3">Historia zamówień</h3>
  <div class="orders-history vstack gap-3">
    ${_order(status: "W realizacji", day: "14.12.2026", number: "1000000002", items: [("/refundacja-nfz-sensor-cgm-test-1-szt", "Sensor CGM Test 1 szt.  - do pompy", "5 szt.", "0,00"), ("/zestaw-infuzyjny-test-refundacja", "Zestaw infuzyjny Test do pomp", "10 szt.", "85,20")])}
    ${_order(status: "Zrealizowane", day: "2.11.2026", number: "1000000001", items: [("/glukoza-w-tabletkach", "Glukoza w tabletkach", "1 szt.", "12,99")])}
    ${_order(status: "Zrealizowane", day: "", number: "1000000000", items: const [])}
  </div>
</turbo-frame>
</body>
</html>
""";

/// One page of a longer history: an order of one product per [orders] entry, and a pager with links to [pages].
String diabetyk24HistoryPage(
  List<({String number, String day, String product})> orders, {
  List<int> pages = const [],
}) =>
    """
<html lang="pl"><body>
<a href="/logout">Wyloguj się</a>
<div class="orders-history vstack gap-3">
  ${orders.map((order) => _order(status: "Zrealizowane", day: order.day, number: order.number, items: [("/${order.product.toLowerCase().replaceAll(" ", "-")}", order.product, "5 szt.", "0,00")])).join()}
</div>
<nav>${pages.map((page) => '<a class="page-link" href="/account/orders-history?page=$page">$page</a>').join()}</nav>
</body></html>
""";

String _order({
  required String status,
  required String day,
  required String number,
  required List<(String, String, String, String)> items,
}) =>
    """
<div class="order nested">
  <div class="order-header">
    <div class="order-header__left">
      <div class="details-item">
        <span class="details-label">Status</span>
        <div class="details-value state" style="color: #01b050;"><span class="state-icon"></span><span> $status </span></div>
      </div>
      <div class="details-item">
        <span class="details-label">Data złożenia</span>
        <span class="details-value">$day</span>
      </div>
      <div class="details-item">
        <span class="details-label">Nr zamówienia</span>
        <span class="details-value">$number</span>
      </div>
      <div class="details-item">
        <span class="details-label">Dokument sprzedaży</span>
        <a class="details-value ui mini button" href="/account/sales-documents/download/zip/$number">Pobierz</a>
      </div>
    </div>
  </div>
  <div class="order-products collapse show" id="collapse-$number">
    <div class="vstack gap-3">
      ${items.map((item) => """
      <div class="order-products__item row align-items-lg-center">
        <div class="col-12 col-lg-8">
          <a href="${item.$1}" class="name">
            <div class="cart-product-image"><img src="/media/x.png" alt=""></div>
            <div class="d-flex gap-2">
              ${item.$2}
              <div class="badge badge-nfz"><i class="ico-nfz"></i></div>
            </div>
          </a>
        </div>
        <div class="col-12 col-lg-4">
          <div class="row justify-content-between align-items-center">
            <div class="col-6 col-lg-6">${item.$3}</div>
            <div class="col-6 col-lg-6 total text-end"><strong>${item.$4} zł</strong></div>
          </div>
        </div>
      </div>""").join()}
    </div>
    <a href="/account/orders-history/$number" class="text-decoration-underline">Zobacz szczegóły zamówienia</a>
  </div>
</div>
""";
