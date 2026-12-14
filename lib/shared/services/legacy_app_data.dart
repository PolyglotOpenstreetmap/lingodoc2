import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Carries settings over from the application ID that LingoDoc used before
/// it became `io.github.lingodoc.lingodoc`.
///
/// The ID decides where the platform keeps the app's data, so without this
/// an upgrade would start with empty preferences (and, on Windows, without
/// the Typst copy that LingoDoc installed).
class LegacyAppData {
  /// Location of the old data directory, given the current one.
  ///
  /// Returns null on platforms where the old data cannot be reached: on
  /// macOS the app is sandboxed and the old container belongs to another
  /// bundle ID.
  @visibleForTesting
  static Directory? legacyDirectoryFor(
    Directory current, {
    required bool isLinux,
    required bool isWindows,
  }) {
    if (isLinux) {
      // ~/.local/share/<application id>
      return Directory(
        p.join(current.parent.path, 'com.example.lingodoc_flutter'),
      );
    }
    if (isWindows) {
      // %APPDATA%\<company>\<product>
      return Directory(
        p.join(current.parent.parent.path, 'com.example', 'lingodoc_flutter'),
      );
    }
    return null;
  }

  /// Copies every file from [legacy] that [current] does not have yet.
  ///
  /// Does nothing once [current] holds preferences, so settings changed
  /// after the upgrade are never overwritten. Returns the number of files
  /// copied.
  @visibleForTesting
  static Future<int> copyMissing(Directory legacy, Directory current) async {
    const prefsFile = 'shared_preferences.json';
    if (!await legacy.exists()) return 0;
    if (await File(p.join(current.path, prefsFile)).exists()) return 0;

    var copied = 0;
    await for (final entity in legacy.list(recursive: true)) {
      if (entity is! File) continue;
      final target = File(
        p.join(current.path, p.relative(entity.path, from: legacy.path)),
      );
      if (await target.exists()) continue;
      await target.parent.create(recursive: true);
      await entity.copy(target.path);
      copied++;
    }
    return copied;
  }

  /// Runs the migration; call before preferences are first read.
  static Future<void> migrate() async {
    try {
      final current = await getApplicationSupportDirectory();
      final legacy = legacyDirectoryFor(
        current,
        isLinux: Platform.isLinux,
        isWindows: Platform.isWindows,
      );
      if (legacy == null) return;
      final copied = await copyMissing(legacy, current);
      if (copied > 0) {
        debugPrint('Migrated $copied file(s) from ${legacy.path}');
      }
    } catch (e) {
      // Starting with default settings beats not starting.
      debugPrint('Legacy app data migration failed: $e');
    }
  }
}
