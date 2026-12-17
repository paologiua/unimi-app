import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

import '../tokens/app_spacing.dart';
import 'app_button.dart';
import 'app_icon.dart';
import 'app_text.dart';

/// Shows a dialog with an optional icon, a title, a message and one button.
Future<void> showAppDialog({
  required BuildContext context,
  required String title,
  required String message,
  IconData? icon,
  String confirmLabel = 'Ok',
}) {
  return showFDialog<void>(
    context: context,
    builder: (context, style, animation) => FDialog(
      animation: animation,
      semanticsLabel: title,
      builder: (context, style) => Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (icon != null) ...[
              AppIcon.tinted(icon, tint: tintFor(context, 0)),
              const SizedBox(height: AppSpacing.lg),
            ],
            AppText.title(title),
            const SizedBox(height: AppSpacing.sm),
            AppText(message, tone: AppTextTone.muted),
            const SizedBox(height: AppSpacing.xl),
            AppButton(
              label: confirmLabel,
              onPress: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    ),
  );
}
