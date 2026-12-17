import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:unimi_app/controllers/notice_controller.dart';
import 'package:unimi_app/design_system/design_system.dart';
import 'package:unimi_app/features/shared/list_skeleton.dart';
import 'package:unimi_app/models/notice.dart';

/// The full text of a notice, downloaded from its page on www.unimi.it.
/// Opened with the [Notice] as route argument.
class NoticeDetailScreen extends ConsumerWidget {
  const NoticeDetailScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notice = ModalRoute.of(context)!.settings.arguments! as Notice;
    final provider = noticeDetailProvider(notice.url);
    return AppScaffold(
      header: const AppDetailHeader(title: 'Avviso'),
      body: AsyncValueView(
        value: ref.watch(provider),
        loading: (_) => const _DetailSkeleton(),
        onRetry: () => ref.invalidate(provider),
        data: (context, detail) => _content(context, notice, detail),
      ),
    );
  }

  Widget _content(BuildContext context, Notice notice, NoticeDetail detail) {
    // The home page summary is better than nothing if the page has no body.
    final paragraphs = detail.paragraphs.isNotEmpty
        ? detail.paragraphs
        : [if (notice.body.isNotEmpty) notice.body];
    return ListView(
      padding: listPagePadding,
      children: [
        Appear(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (detail.date.isNotEmpty) ...[
                AppText.caption(detail.date),
                const SizedBox(height: AppSpacing.xs),
              ],
              AppText.headline(
                detail.title.isNotEmpty ? detail.title : notice.title,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        for (final (i, paragraph) in paragraphs.indexed)
          Appear(
            index: i + 1,
            child: Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: AppText(paragraph),
            ),
          ),
      ],
    );
  }
}

class _DetailSkeleton extends StatelessWidget {
  const _DetailSkeleton();

  @override
  Widget build(BuildContext context) => ListView(
    physics: const NeverScrollableScrollPhysics(),
    padding: listPagePadding,
    children: const [
      AppSkeleton(width: 140, height: 14),
      SizedBox(height: AppSpacing.sm),
      AppSkeleton(height: 56, radius: AppRadii.md),
      SizedBox(height: AppSpacing.lg),
      AppSkeleton(height: 200, radius: AppRadii.lg),
    ],
  );
}
