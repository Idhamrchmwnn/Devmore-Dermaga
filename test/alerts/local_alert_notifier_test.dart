import 'dart:io';
import 'dart:ui';

import 'package:dermaga/src/alerts/alert_notifier.dart';
import 'package:dermaga/src/alerts/local_alert_notifier.dart';
import 'package:dermaga/src/platform/platform_adapter.dart';
import 'package:dermaga/src/servers/server.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('dexterous.com/flutter/local_notifications');
  late List<MethodCall> calls;
  late Map<String, Object?> answers;
  late List<Locale> locales;
  late LocalAlertNotifier notifier;

  setUp(() {
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    calls = [];
    answers = {'initialize': true};
    locales = const [Locale('en')];
    binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      calls.add(call);
      return answers[call.method];
    });
    notifier = LocalAlertNotifier(locales: () => locales);
  });

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, null);
  });

  DeploymentFailure failure({
    String serverId = 's1',
    int? pullRequestId,
    bool isRestart = false,
  }) => DeploymentFailure(
    server: Server(
      id: serverId,
      name: 'Home lab',
      baseUrl: Uri.parse('https://example.com'),
      platform: ServerPlatform.coolify,
    ),
    app: const PlatformApp(
      id: 'app1',
      name: 'blog',
      status: AppStatus(AppState.running),
    ),
    deployment: Deployment(
      id: 'd1',
      status: DeploymentStatus.failed,
      createdAt: null,
      isRestart: isRestart,
      pullRequestId: pullRequestId,
      commitMessage: 'private message',
    ),
  );

  Map<Object?, Object?> shown() =>
      calls.lastWhere((call) => call.method == 'show').arguments
          as Map<Object?, Object?>;
  Object? tag() =>
      (shown()['platformSpecifics']! as Map<Object?, Object?>)['tag'];

  test('names the app and the server, but not the commit', () async {
    await notifier.show(failure());

    expect(calls.first.method, 'initialize');
    expect(shown()['title'], 'blog: deployment failed');
    expect(shown()['body'], contains('Home lab'));
    expect('$calls', isNot(contains('private message')));
  });

  test('does not present a preview or restart as a failed deployment of '
      'the app', () async {
    await notifier.show(failure(pullRequestId: 7));
    expect(shown()['title'], 'blog: preview of PR #7 failed');

    await notifier.show(failure(isRestart: true));
    expect(shown()['title'], 'blog: restart failed');
  });

  test('uses the language of the phone, or English', () async {
    locales = const [Locale('id', 'ID')];
    await notifier.show(failure());
    expect(shown()['title'], 'blog: deployment gagal');

    locales = const [Locale('fr')];
    await notifier.show(failure());
    expect(shown()['title'], 'blog: deployment failed');
  });

  test('replaces only a notification about the same target', () async {
    final tags = <Object?>{};
    for (final item in [
      failure(),
      failure(),
      failure(pullRequestId: 7),
      failure(serverId: 's2'),
    ]) {
      await notifier.show(item);
      tags.add(tag());
    }

    expect(tags, hasLength(3));
    expect(tags, isNot(contains(null)));
  });

  test('treats an unknown permission as not allowed', () async {
    expect(await notifier.isAllowed(), isFalse);
    expect(await notifier.requestPermission(), isFalse);

    answers
      ..['areNotificationsEnabled'] = true
      ..['requestNotificationsPermission'] = true;
    expect(await notifier.isAllowed(), isTrue);
    expect(await notifier.requestPermission(), isTrue);
  });

  // Release builds remove resources that only Dart mentions, and a missing
  // icon hides the notification without any error.
  test('the notification icon exists and is kept in release builds', () async {
    await notifier.show(failure());
    final details = shown()['platformSpecifics']! as Map<Object?, Object?>;
    final icon = details['icon']! as String;

    const resources = 'android/app/src/main/res';
    expect(File('$resources/drawable/$icon.xml').existsSync(), isTrue);
    expect(
      File('$resources/raw/keep.xml').readAsStringSync(),
      contains('@drawable/$icon'),
    );
  });
}
