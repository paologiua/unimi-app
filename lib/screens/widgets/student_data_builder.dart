import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:unimi_app/controllers/student_controller.dart';
import 'package:unimi_app/models/student_data.dart';

/// Shows [builder] with the student's data, a spinner while it loads and a
/// retry button if it fails.
class StudentDataBuilder extends ConsumerWidget {
  const StudentDataBuilder({super.key, required this.builder});

  final Widget Function(BuildContext context, StudentData data) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final student = ref.watch(studentControllerProvider);

    return student.when(
      // Keep showing the old data during a pull-to-refresh.
      skipLoadingOnRefresh: true,
      data: (data) => builder(context, data),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, __) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Impossibile caricare i dati da unimia.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FButton(
                label: const Text('Riprova'),
                onPress: () => ref.invalidate(studentControllerProvider),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
