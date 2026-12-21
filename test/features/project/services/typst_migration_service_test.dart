import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lingodoc/features/project/services/typst_migration_service.dart';
import 'package:path/path.dart' as p;

void main() {
  final service = TypstMigrationService();

  group('migrateSource', () {
    test('replaces boolean outline indent', () {
      expect(
        service.migrateSource(
          '#outline(\n  title: [Contents],\n  indent: true,\n)\n',
        ),
        '#outline(\n  title: [Contents],\n  indent: auto,\n)\n',
      );
      expect(
        service.migrateSource('#set outline(indent:false)'),
        '#set outline(indent:none)',
      );
    });

    test('leaves indent outside outline calls alone', () {
      const source =
          '#set par(first-line-indent: 1em)\n'
          '#let opts = (indent: true)\n'
          '#outline(title: [A (b)])\n'
          '#list(indent: true)\n';
      expect(service.migrateSource(source), source);
    });

    test('replaces the Linux Libertine font', () {
      expect(
        service.migrateSource(
          '#set text(font: ("Linux Libertine", "Noto Sans"))',
        ),
        '#set text(font: ("Libertinus Serif", "Noto Sans"))',
      );
    });

    test('does not touch comments', () {
      const source =
          '// #outline(indent: true)\n'
          '/* font: "Linux Libertine"\n   #outline(indent: true) */\n'
          '#link("https://example.com")\n';
      expect(service.migrateSource(source), source);
    });

    test('is a no-op on current syntax', () {
      const source =
          '#set text(font: "Libertinus Serif")\n#outline(indent: auto)\n';
      expect(service.migrateSource(source), source);
    });
  });

  group('project', () {
    late Directory project;

    setUp(() async {
      project = await Directory.systemTemp.createTemp('lingodoc_migrate_');
    });

    tearDown(() async {
      await project.delete(recursive: true);
    });

    test('scan reports file, line and replacement; apply rewrites', () async {
      final main = File(p.join(project.path, 'main.typ'));
      await main.writeAsString(
        '#set text(\n  font: "Linux Libertine",\n)\n'
        '#outline(\n  indent: true,\n)\n',
      );
      final chapter = File(p.join(project.path, 'chapters', '01.typ'));
      await chapter.create(recursive: true);
      await chapter.writeAsString('= Intro\n');
      final hidden = File(p.join(project.path, '.cache', 'old.typ'));
      await hidden.create(recursive: true);
      await hidden.writeAsString('#outline(indent: true)');

      final issues = await service.scanProject(project.path);
      expect(issues.map((i) => (p.basename(i.filePath), i.line, i.after)), [
        ('main.typ', 2, '"Libertinus Serif"'),
        ('main.typ', 5, 'indent: auto'),
      ]);

      final changed = await service.apply(issues);
      expect(changed, [main.path]);
      expect(
        await main.readAsString(),
        '#set text(\n  font: "Libertinus Serif",\n)\n'
        '#outline(\n  indent: auto,\n)\n',
      );
      expect(await hidden.readAsString(), '#outline(indent: true)');
      expect(await service.scanProject(project.path), isEmpty);
    });
  });
}
