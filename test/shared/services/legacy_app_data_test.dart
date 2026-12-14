import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lingodoc/shared/services/legacy_app_data.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory root;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('lingodoc_legacy_');
  });

  tearDown(() async {
    await root.delete(recursive: true);
  });

  test('legacy directory per platform', () {
    final linux = Directory(p.join('share', 'io.github.lingodoc.lingodoc'));
    expect(
      LegacyAppData.legacyDirectoryFor(
        linux,
        isLinux: true,
        isWindows: false,
      )!.path,
      p.join('share', 'com.example.lingodoc_flutter'),
    );

    final windows = Directory(p.join('Roaming', 'LingoDoc', 'LingoDoc'));
    expect(
      LegacyAppData.legacyDirectoryFor(
        windows,
        isLinux: false,
        isWindows: true,
      )!.path,
      p.join('Roaming', 'com.example', 'lingodoc_flutter'),
    );

    expect(
      LegacyAppData.legacyDirectoryFor(linux, isLinux: false, isWindows: false),
      isNull,
    );
  });

  test('copies preferences and nested files into an empty directory', () async {
    final legacy = Directory(p.join(root.path, 'old'));
    final current = Directory(p.join(root.path, 'new'));
    await File(
      p.join(legacy.path, 'shared_preferences.json'),
    ).create(recursive: true).then((f) => f.writeAsString('{"a":1}'));
    await File(
      p.join(legacy.path, 'bin', 'typst.exe'),
    ).create(recursive: true).then((f) => f.writeAsString('binary'));

    expect(await LegacyAppData.copyMissing(legacy, current), 2);
    expect(
      await File(
        p.join(current.path, 'shared_preferences.json'),
      ).readAsString(),
      '{"a":1}',
    );
    expect(
      await File(p.join(current.path, 'bin', 'typst.exe')).readAsString(),
      'binary',
    );
    // The old data is left in place.
    expect(
      await File(p.join(legacy.path, 'shared_preferences.json')).exists(),
      isTrue,
    );
  });

  test('never overwrites existing preferences', () async {
    final legacy = Directory(p.join(root.path, 'old'));
    final current = Directory(p.join(root.path, 'new'));
    await File(
      p.join(legacy.path, 'shared_preferences.json'),
    ).create(recursive: true).then((f) => f.writeAsString('old'));
    await File(
      p.join(current.path, 'shared_preferences.json'),
    ).create(recursive: true).then((f) => f.writeAsString('new'));

    expect(await LegacyAppData.copyMissing(legacy, current), 0);
    expect(
      await File(
        p.join(current.path, 'shared_preferences.json'),
      ).readAsString(),
      'new',
    );
  });

  test('does nothing without legacy data', () async {
    expect(
      await LegacyAppData.copyMissing(
        Directory(p.join(root.path, 'missing')),
        Directory(p.join(root.path, 'new')),
      ),
      0,
    );
  });
}
