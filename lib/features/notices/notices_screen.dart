import 'package:flutter/widgets.dart';
import 'package:unimi_app/design_system/design_system.dart';
import 'package:unimi_app/features/shared/list_skeleton.dart';
import 'package:unimi_app/features/shared/student_data_view.dart';
import 'package:unimi_app/models/notice.dart';

/// Notices from the university ("Avvisi - studenti").
class NoticesScreen extends StatelessWidget {
  const NoticesScreen({super.key});

  @override
  Widget build(BuildContext context) => AppScaffold(
    header: const AppDetailHeader(title: 'Avvisi'),
    body: StudentDataView(
      loading: (_) => const ListSkeleton(),
      builder: (context, student) => _content(student.notices),
    ),
  );

  Widget _content(List<Notice> notices) {
    if (notices.isEmpty) {
      return const EmptyState(
        icon: AppIcons.notice,
        title: 'Nessun avviso',
        message: 'Non ci sono avvisi per te in questo momento.',
      );
    }

    return StudentRefresh(
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: listPagePadding,
        itemCount: notices.length,
        separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
        itemBuilder: (_, i) => Appear(
          index: i,
          child: AppCard(
            child: MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(notices[i].title, variant: AppTextVariant.bodyStrong),
                  if (notices[i].body.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xs),
                    AppText(
                      notices[i].body,
                      variant: AppTextVariant.bodySmall,
                      tone: AppTextTone.muted,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
