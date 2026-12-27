import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../l10n/app_localizations.dart';
import '../platform/platform_adapter.dart';
import 'alert_notifier.dart';

class LocalAlertNotifier implements AlertNotifier {
  LocalAlertNotifier({List<Locale> Function()? locales})
    : _locales = locales ?? _phoneLocales;

  static const _icon = 'ic_notification';

  /// Android remembers this and the user's settings for it.
  static const _channelId = 'failed_deployments';

  final List<Locale> Function() _locales;
  final _plugin = FlutterLocalNotificationsPlugin();

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  static List<Locale> _phoneLocales() =>
      WidgetsBinding.instance.platformDispatcher.locales;

  @override
  Future<bool> isAllowed() async =>
      await _android?.areNotificationsEnabled() ?? false;

  @override
  Future<bool> requestPermission() async =>
      await _android?.requestNotificationsPermission() ?? false;

  @override
  Future<void> openSettings() async {
    await _plugin.openAppNotificationSettings();
  }

  @override
  Future<void> show(DeploymentFailure failure) async {
    // There is no widget tree in the background, so look the texts up here.
    final l10n = lookupAppLocalizations(
      basicLocaleListResolution(_locales(), AppLocalizations.supportedLocales),
    );
    final DeploymentFailure(:server, :app, :deployment) = failure;

    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings(_icon),
      ),
    );
    await _plugin.show(
      // The tag tells notifications apart instead.
      id: 0,
      title: _title(l10n, app, deployment),
      body: l10n.alertBody(server.name),
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          l10n.alertChannelName,
          icon: _icon,
          importance: Importance.high,
          priority: Priority.high,
          tag: '${server.id}/${app.id}/${deployment.pullRequestId ?? ''}',
        ),
      ),
    );
  }

  String _title(
    AppLocalizations l10n,
    PlatformApp app,
    Deployment deployment,
  ) => switch (deployment) {
    Deployment(pullRequestId: final id?) => l10n.alertPreviewFailed(
      app.name,
      '$id',
    ),
    Deployment(isRestart: true) => l10n.alertRestartFailed(app.name),
    _ => l10n.alertDeploymentFailed(app.name),
  };
}
