/// Stand-ins for the parts of `firebase_messaging` that the upstream Lichess code refers to.
///
/// ChessDotStock does not include Firebase: it has no push notifications and collects no data. The
/// upstream notification service is never started, but keeping it compiling against these types
/// keeps the difference with upstream small.
library;

typedef BackgroundMessageHandler = Future<void> Function(RemoteMessage message);

class const RemoteNotification({final String? title, final String? body});

class const RemoteMessage({
  final Map<String, dynamic> data = const {},
  final RemoteNotification? notification,
  final String? messageId,
});

enum AuthorizationStatus() {
  authorized,
  denied,
  notDetermined,
  provisional,
}

enum AppleNotificationSetting() {
  disabled,
  enabled,
  notSupported,
}

enum AppleShowPreviewSetting() {
  always,
  never,
  notSupported,
  whenAuthenticated,
}

class const NotificationSettings({
  final AppleNotificationSetting alert = AppleNotificationSetting.disabled,
  final AppleNotificationSetting announcement = AppleNotificationSetting.disabled,
  final AuthorizationStatus authorizationStatus = AuthorizationStatus.denied,
  final AppleNotificationSetting badge = AppleNotificationSetting.disabled,
  final AppleNotificationSetting carPlay = AppleNotificationSetting.disabled,
  final AppleNotificationSetting lockScreen = AppleNotificationSetting.disabled,
  final AppleNotificationSetting notificationCenter = AppleNotificationSetting.disabled,
  final AppleShowPreviewSetting showPreviews = AppleShowPreviewSetting.never,
  final AppleNotificationSetting timeSensitive = AppleNotificationSetting.disabled,
  final AppleNotificationSetting criticalAlert = AppleNotificationSetting.disabled,
  final AppleNotificationSetting sound = AppleNotificationSetting.disabled,
  final AppleNotificationSetting providesAppNotificationSettings =
      AppleNotificationSetting.disabled,
});

/// A messaging service that never delivers anything.
class const FirebaseMessaging() {
  Future<void> setAutoInitEnabled(bool enabled) async {}

  Future<NotificationSettings> requestPermission({
    bool alert = true,
    bool announcement = false,
    bool badge = true,
    bool carPlay = false,
    bool criticalAlert = false,
    bool provisional = false,
    bool sound = true,
    bool providesAppNotificationSettings = false,
  }) async => const NotificationSettings();

  Future<NotificationSettings> getNotificationSettings() async => const NotificationSettings();

  Future<String?> getToken() async => null;

  Future<String?> getAPNSToken() async => null;

  Future<RemoteMessage?> getInitialMessage() async => null;

  Stream<String> get onTokenRefresh => const Stream.empty();
}
