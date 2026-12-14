import 'dart:io';

import 'package:path/path.dart' as p;

/// One outdated construct found in a project file.
class TypstMigrationIssue {
  const TypstMigrationIssue({
    required this.filePath,
    required this.line,
    required this.before,
    required this.after,
  });

  /// Absolute path of the file.
  final String filePath;

  /// 1-based line number.
  final int line;

  /// The outdated text, e.g. `indent: true`.
  final String before;

  /// Its replacement, e.g. `indent: auto`.
  final String after;
}

/// Finds and rewrites Typst syntax that projects created with older LingoDoc
/// versions contain and that current Typst no longer accepts.
///
/// Only constructs that LingoDoc's own templates used to generate are covered:
///
/// - `outline(indent: true)` / `outline(indent: false)`: booleans were removed
///   from `outline.indent`; the replacements are `auto` and `none`.
/// - the font `"Linux Libertine"`, which Typst no longer bundles; its
///   successor is `"Libertinus Serif"`.
class TypstMigrationService {
  static const String _oldFont = '"Linux Libertine"';
  static const String _newFont = '"Libertinus Serif"';

  static final RegExp _outlineCall = RegExp(r'\boutline\s*\(');
  static final RegExp _boolIndent = RegExp(
    r'\bindent(\s*):(\s*)(true|false)\b',
  );

  /// Scans every `.typ` file of the project and returns what needs updating.
  Future<List<TypstMigrationIssue>> scanProject(String projectPath) async {
    final issues = <TypstMigrationIssue>[];
    for (final file in await _typstFiles(projectPath)) {
      final String content;
      try {
        content = await file.readAsString();
      } on FileSystemException {
        continue; // Unreadable or not UTF-8: leave it alone.
      }
      issues.addAll(
        _findEdits(content).map((e) => e.toIssue(file.path, content)),
      );
    }
    return issues;
  }

  /// Rewrites the files named in [issues] and returns the paths it changed.
  ///
  /// Files are scanned again, so edits made since [scanProject] are kept.
  Future<List<String>> apply(List<TypstMigrationIssue> issues) async {
    final changed = <String>[];
    for (final filePath in issues.map((i) => i.filePath).toSet()) {
      final file = File(filePath);
      final content = await file.readAsString();
      final migrated = migrateSource(content);
      if (migrated != content) {
        await file.writeAsString(migrated);
        changed.add(filePath);
      }
    }
    return changed;
  }

  /// Returns [source] with all outdated constructs replaced.
  String migrateSource(String source) {
    final edits = _findEdits(source)
      ..sort((a, b) => b.start.compareTo(a.start));
    var result = source;
    for (final edit in edits) {
      result = result.replaceRange(edit.start, edit.end, edit.replacement);
    }
    return result;
  }

  List<_Edit> _findEdits(String source) {
    final code = _blankComments(source);
    final edits = <_Edit>[];

    for (final call in _outlineCall.allMatches(code)) {
      final end = _closingParen(code, call.end);
      for (final m in _boolIndent.allMatches(code.substring(call.end, end))) {
        final value = m.group(3) == 'true' ? 'auto' : 'none';
        edits.add(
          _Edit(
            call.end + m.start,
            call.end + m.end,
            'indent${m.group(1)}:${m.group(2)}$value',
          ),
        );
      }
    }

    var index = code.indexOf(_oldFont);
    while (index != -1) {
      edits.add(_Edit(index, index + _oldFont.length, _newFont));
      index = code.indexOf(_oldFont, index + _oldFont.length);
    }

    edits.sort((a, b) => a.start.compareTo(b.start));
    return edits;
  }

  /// Replaces the contents of `//` and `/* */` comments with spaces, keeping
  /// offsets and line breaks, so commented-out code is not rewritten.
  String _blankComments(String source) {
    final out = StringBuffer();
    var i = 0;
    var inString = false;
    while (i < source.length) {
      final c = source[i];
      final next = i + 1 < source.length ? source[i + 1] : '';
      if (inString) {
        out.write(c);
        if (c == r'\' && next.isNotEmpty) {
          out.write(next);
          i++;
        } else if (c == '"') {
          inString = false;
        }
        i++;
      } else if (c == '"') {
        inString = true;
        out.write(c);
        i++;
      } else if (c == '/' && next == '/' && (i == 0 || source[i - 1] != ':')) {
        while (i < source.length && source[i] != '\n') {
          out.write(' ');
          i++;
        }
      } else if (c == '/' && next == '*') {
        final close = source.indexOf('*/', i + 2);
        final end = close == -1 ? source.length : close + 2;
        for (; i < end; i++) {
          out.write(source[i] == '\n' ? '\n' : ' ');
        }
      } else {
        out.write(c);
        i++;
      }
    }
    return out.toString();
  }

  /// Offset just past the parenthesis matching the one that ends at [from].
  int _closingParen(String code, int from) {
    var depth = 1;
    var inString = false;
    for (var i = from; i < code.length; i++) {
      final c = code[i];
      if (inString) {
        if (c == r'\') {
          i++;
        } else if (c == '"') {
          inString = false;
        }
      } else if (c == '"') {
        inString = true;
      } else if (c == '(') {
        depth++;
      } else if (c == ')') {
        if (--depth == 0) return i;
      }
    }
    return code.length;
  }

  Future<List<File>> _typstFiles(String projectPath) async {
    final files = <File>[];
    Future<void> walk(Directory dir) async {
      final List<FileSystemEntity> entries;
      try {
        entries = await dir.list(followLinks: false).toList();
      } on FileSystemException {
        return;
      }
      for (final entity in entries) {
        final name = p.basename(entity.path);
        if (name.startsWith('.')) continue;
        if (entity is Directory) {
          await walk(entity);
        } else if (entity is File && name.endsWith('.typ')) {
          files.add(entity);
        }
      }
    }

    await walk(Directory(projectPath));
    files.sort((a, b) => a.path.compareTo(b.path));
    return files;
  }
}

class _Edit {
  _Edit(this.start, this.end, this.replacement);

  final int start;
  final int end;
  final String replacement;

  TypstMigrationIssue toIssue(String filePath, String source) {
    return TypstMigrationIssue(
      filePath: filePath,
      line: '\n'.allMatches(source.substring(0, start)).length + 1,
      before: source.substring(start, end),
      after: replacement,
    );
  }
}
