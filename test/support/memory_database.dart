import 'package:dermaga/src/storage/app_database.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';

/// Closes query streams synchronously so widget tests end without timers.
AppDatabase memoryDatabase() => AppDatabase(
  DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true),
);
