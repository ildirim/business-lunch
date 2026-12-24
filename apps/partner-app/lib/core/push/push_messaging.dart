/// A push notification received while the app is running.
class PushMessage {
  const PushMessage({required this.title, required this.body, this.data = const {}});
  final String title;
  final String body;
  final Map<String, String> data;
}

/// Push messaging port (Firebase Cloud Messaging in production).
///
/// The app depends only on this interface. To enable FCM: add `firebase_core` and
/// `firebase_messaging`, the platform config files (`google-services.json`,
/// `GoogleService-Info.plist`), and an `FcmPushMessaging` implementation that returns the FCM
/// token here; it is then sent with device registration (`pushToken`). Until then the in-app
/// notification inbox from the API is the delivery channel.
abstract interface class PushMessaging {
  /// The device push token, or null when push is not configured / not permitted.
  Future<String?> token();

  Stream<PushMessage> get messages;
}

/// Used when no push provider is configured: no token, no messages.
class DisabledPushMessaging implements PushMessaging {
  const DisabledPushMessaging();

  @override
  Future<String?> token() async => null;

  @override
  Stream<PushMessage> get messages => const Stream.empty();
}
