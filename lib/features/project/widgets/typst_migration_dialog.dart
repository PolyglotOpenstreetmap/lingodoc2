import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;

import '../services/typst_migration_service.dart';

/// Asks whether outdated Typst syntax in the opened project should be updated.
///
/// Pops with `true` when the user chooses to update the files.
class TypstMigrationDialog extends StatelessWidget {
  const TypstMigrationDialog({
    super.key,
    required this.projectPath,
    required this.issues,
  });

  final String projectPath;
  final List<TypstMigrationIssue> issues;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mono = theme.textTheme.bodySmall?.copyWith(fontFamily: 'monospace');

    return AlertDialog(
      title: const Text('Update project for current Typst?'),
      content: SizedBox(
        width: 520,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'This project uses syntax that current Typst versions no longer '
              'accept, so it may not compile. LingoDoc can make these changes:',
            ),
            const SizedBox(height: 12),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final issue in issues)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${p.relative(issue.filePath, from: projectPath)}'
                            ', line ${issue.line}',
                            style: theme.textTheme.bodySmall,
                          ),
                          Text(
                            '${issue.before}  →  ${issue.after}',
                            style: mono,
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Not Now'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Update Files'),
        ),
      ],
    );
  }
}
