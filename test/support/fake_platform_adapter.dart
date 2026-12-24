import 'dart:async';

import 'package:dermaga/src/platform/platform_adapter.dart';

class FakePlatformAdapter implements PlatformAdapter {
  List<PlatformApp> apps = [];
  Object? listError;

  /// When set, [listApps] stays in progress until this completes.
  Completer<void>? gate;

  int listCalls = 0;

  @override
  Future<List<PlatformApp>> listApps() async {
    listCalls++;
    await gate?.future;
    if (listError case final error?) throw error;
    return apps;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}
