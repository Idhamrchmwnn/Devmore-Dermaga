import 'dart:async';

import 'package:dermaga/src/platform/platform_adapter.dart';

class FakePlatformAdapter implements PlatformAdapter {
  List<PlatformApp> apps = [];
  Object? listError;

  /// When set, [listApps] stays in progress until this completes.
  Completer<void>? gate;

  int listCalls = 0;

  AppStatus status = const AppStatus(AppState.running, AppHealth.healthy);
  Object? statusError;
  int statusCalls = 0;

  Object? actionError;

  /// When set, [deploy] and [restart] stay in progress until this completes.
  Completer<void>? actionGate;

  final List<String> deployed = [];
  final List<String> restarted = [];

  @override
  Future<List<PlatformApp>> listApps() async {
    listCalls++;
    await gate?.future;
    if (listError case final error?) throw error;
    return apps;
  }

  @override
  Future<AppStatus> getStatus(String appId) async {
    statusCalls++;
    if (statusError case final error?) throw error;
    return status;
  }

  @override
  Future<String> deploy(String appId) => _act(deployed, appId);

  @override
  Future<String> restart(String appId) => _act(restarted, appId);

  Future<String> _act(List<String> calls, String appId) async {
    calls.add(appId);
    await actionGate?.future;
    if (actionError case final error?) throw error;
    return 'dep1';
  }

  /// Every deployment on the server, newest first.
  List<Deployment> deployments = [];
  Object? deploymentsError;

  /// Used instead of [deployments] and [deploymentsError] for these apps.
  final Map<String, List<Deployment>> deploymentsByApp = {};
  final Map<String, Object> deploymentsErrorByApp = {};

  /// When set, [listDeployments] stays in progress until this completes.
  Completer<void>? deploymentsGate;

  /// The `skip` of every call.
  final List<int> deploymentSkips = [];

  @override
  Future<List<Deployment>> listDeployments(
    String appId, {
    int skip = 0,
    int take = 20,
  }) async {
    deploymentSkips.add(skip);
    final all = deploymentsByApp[appId] ?? deployments;
    final page = all.skip(skip).take(take).toList();
    await deploymentsGate?.future;
    if (deploymentsErrorByApp[appId] ?? deploymentsError case final error?) {
      throw error;
    }
    return page;
  }

  String logs = '';
  Object? logsError;

  /// When set, [getLogs] stays in progress until this completes.
  Completer<void>? logsGate;

  /// The app and number of lines of every call.
  final List<(String, int)> logCalls = [];

  @override
  Future<String> getLogs(String appId, {int lines = 100}) async {
    logCalls.add((appId, lines));
    await logsGate?.future;
    if (logsError case final error?) throw error;
    return logs;
  }
}
