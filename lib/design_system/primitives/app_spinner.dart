import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

enum AppSpinnerSize { sm, md, lg }

/// Indeterminate loading indicator.
class AppSpinner extends StatelessWidget {
  const AppSpinner({super.key, this.size = AppSpinnerSize.md, this.semanticLabel});

  final AppSpinnerSize size;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => FCircularProgress(
        size: switch (size) {
          AppSpinnerSize.sm => FCircularProgressSizeVariant.sm,
          AppSpinnerSize.md => FCircularProgressSizeVariant.md,
          AppSpinnerSize.lg => FCircularProgressSizeVariant.xl,
        },
        semanticsLabel: semanticLabel ?? 'Caricamento',
      );
}
