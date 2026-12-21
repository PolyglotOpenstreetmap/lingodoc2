import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Keyboard shortcut helpers that follow the platform's conventions:
/// Command (⌘) on macOS, Control everywhere else.
class PlatformShortcuts {
  const PlatformShortcuts._();

  static bool get isMac => defaultTargetPlatform == TargetPlatform.macOS;

  /// The platform's main shortcut modifier, for [LogicalKeySet]s.
  static LogicalKeyboardKey get primaryModifier =>
      isMac ? LogicalKeyboardKey.meta : LogicalKeyboardKey.control;

  /// [key] with the platform's main modifier (⌘ or Ctrl) held.
  static SingleActivator primary(
    LogicalKeyboardKey key, {
    bool shift = false,
    bool alt = false,
  }) {
    return SingleActivator(
      key,
      control: !isMac,
      meta: isMac,
      shift: shift,
      alt: alt,
    );
  }

  /// Opens find and replace: Ctrl+H, or ⌥⌘F on macOS where ⌘H hides the app.
  static SingleActivator get replace => isMac
      ? primary(LogicalKeyboardKey.keyF, alt: true)
      : primary(LogicalKeyboardKey.keyH);

  /// Label for [replace].
  static String get replaceLabel => label(isMac ? 'Ctrl+Alt+F' : 'Ctrl+H');

  /// Label for redo: Ctrl+Y, or ⇧⌘Z on macOS.
  static String get redoLabel => label(isMac ? 'Ctrl+Shift+Z' : 'Ctrl+Y');

  /// Whether the platform's main modifier is currently held.
  static bool get isPrimaryPressed {
    final keyboard = HardwareKeyboard.instance;
    return isMac ? keyboard.isMetaPressed : keyboard.isControlPressed;
  }

  /// Formats a shortcut written the Windows/Linux way (`Ctrl+Shift+N`) for
  /// display: unchanged there, `⇧⌘N` on macOS.
  static String label(String shortcut) {
    if (!isMac) return shortcut;
    const symbols = {'Alt': '⌥', 'Shift': '⇧', 'Ctrl': '⌘'};
    final parts = shortcut.split('+');
    // "Ctrl++" style: a trailing empty part means the key itself is "+".
    final key = parts.last.isEmpty ? '+' : parts.last;
    final modifiers = parts.take(parts.length - 1).toSet();
    final buffer = StringBuffer();
    for (final entry in symbols.entries) {
      if (modifiers.contains(entry.key)) buffer.write(entry.value);
    }
    buffer.write(key);
    return buffer.toString();
  }
}
