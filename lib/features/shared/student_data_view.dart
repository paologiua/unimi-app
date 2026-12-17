import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:unimi_app/controllers/student_controller.dart';
import 'package:unimi_app/design_system/design_system.dart';
import 'package:unimi_app/models/student_data.dart';

/// Shows [builder] with the student's data, [loading] while it loads and an
/// error state with retry if it fails. Shared by every flow that shows
/// unimia data.
class StudentDataView extends ConsumerWidget {
  const StudentDataView({super.key, required this.builder, required this.loading});

  final Widget Function(BuildContext context, StudentData data) builder;
  final WidgetBuilder loading;

  @override
  Widget build(BuildContext context, WidgetRef ref) => AsyncValueView(
        value: ref.watch(studentControllerProvider),
        data: builder,
        loading: loading,
        onRetry: () => ref.invalidate(studentControllerProvider),
      );
}

/// Pull-to-refresh that downloads the student's data again.
class StudentRefresh extends ConsumerWidget {
  const StudentRefresh({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) => RefreshIndicator.adaptive(
        color: context.colors.primary,
        onRefresh: () async {
          try {
            await ref.read(studentControllerProvider.notifier).refresh();
          } catch (_) {
            // StudentDataView shows the error.
          }
        },
        child: child,
      );
}
