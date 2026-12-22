import "package:serverpod/serverpod.dart";

import "../core/poller.dart";
import "apartment_service.dart";

/// Renews the ToMojDom tokens before they expire (the portal's tokens live minutes to hours) and syncs each household
/// every [apartmentSyncInterval]. A pass only calls ToMojDom for the tokens that are due, so it runs often: the web app
/// checks its token every 10 s, and a pass that comes too late loses the session for good.
class ApartmentPoller extends Poller {
  ApartmentPoller(super.pod) : super(name: "ToMojDom: pass", interval: const Duration(minutes: 1));

  final _service = ApartmentService();

  @override
  Future<void> poll(Session session) => _service.tick(session);
}
