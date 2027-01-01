/// Calls to our own server.
abstract class ServerConfig {
  /// The time for a whole call that carries a file or waits for an outside service. The client's usual 20 seconds cover
  /// the transfer too, and a photo of a few megabytes does not make it in time on a weak connection.
  static const patientTimeout = Duration(minutes: 2);
}
