abstract class InboxConfig {
  /// The most senders a household can trust. Same as `InboxEndpoint.maxTrustedSenders`, which drops the rest.
  static const maxTrustedSenders = 50;
}
