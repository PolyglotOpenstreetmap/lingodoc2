import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingodoc/shared/utils/platform_shortcuts.dart';

void main() {
  tearDown(() => debugDefaultTargetPlatformOverride = null);

  test('uses Control on Linux and Windows', () {
    for (final platform in [TargetPlatform.linux, TargetPlatform.windows]) {
      debugDefaultTargetPlatformOverride = platform;
      final save = PlatformShortcuts.primary(LogicalKeyboardKey.keyS);
      expect(save.control, isTrue);
      expect(save.meta, isFalse);
      expect(PlatformShortcuts.primaryModifier, LogicalKeyboardKey.control);
      expect(PlatformShortcuts.label('Ctrl+Shift+N'), 'Ctrl+Shift+N');
      expect(PlatformShortcuts.replace.trigger, LogicalKeyboardKey.keyH);
      expect(PlatformShortcuts.replaceLabel, 'Ctrl+H');
      expect(PlatformShortcuts.redoLabel, 'Ctrl+Y');
    }
  });

  test('uses Command on macOS', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    final newProject = PlatformShortcuts.primary(
      LogicalKeyboardKey.keyN,
      shift: true,
    );
    expect(newProject.meta, isTrue);
    expect(newProject.control, isFalse);
    expect(newProject.shift, isTrue);
    expect(PlatformShortcuts.primaryModifier, LogicalKeyboardKey.meta);

    expect(PlatformShortcuts.label('Ctrl+S'), '⌘S');
    expect(PlatformShortcuts.label('Ctrl+Shift+N'), '⇧⌘N');
    expect(PlatformShortcuts.label('Ctrl+Alt+J'), '⌥⌘J');
    expect(PlatformShortcuts.label('Ctrl+,'), '⌘,');
    expect(PlatformShortcuts.label('F5'), 'F5');

    // ⌘H hides the app on macOS, so replace moves to ⌥⌘F.
    final replace = PlatformShortcuts.replace;
    expect(replace.trigger, LogicalKeyboardKey.keyF);
    expect(replace.meta && replace.alt, isTrue);
    expect(PlatformShortcuts.replaceLabel, '⌥⌘F');
    expect(PlatformShortcuts.redoLabel, '⇧⌘Z');
  });
}
