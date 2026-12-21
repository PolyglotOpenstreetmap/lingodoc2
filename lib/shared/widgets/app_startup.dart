import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/typst/services/typst_startup_check.dart';
import 'main_layout.dart';

/// Startup wrapper: opens the main UI and starts the Typst check.
///
/// The app is fully usable for editing without Typst. Only the preview
/// depends on it, and the preview panel offers the installation itself.
class AppStartup extends ConsumerWidget {
  const AppStartup({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Start looking for Typst now so the preview knows by the time a
    // project is open.
    ref.watch(typstStatusProvider);
    return const MainLayout();
  }
}
