import 'package:flutter/widgets.dart';
import 'package:unimi_app/design_system/design_system.dart';
import 'package:unimi_app/features/shared/formatters.dart';
import 'package:unimi_app/features/shared/list_skeleton.dart';
import 'package:unimi_app/features/shared/student_data_view.dart';
import 'package:unimi_app/models/fees.dart';

/// Tuition fees of the current academic year: what is paid and what is due.
class FeesScreen extends StatelessWidget {
  const FeesScreen({super.key});

  @override
  Widget build(BuildContext context) => AppScaffold(
    header: const AppDetailHeader(title: 'Tasse'),
    body: StudentDataView(
      loading: (_) => const ListSkeleton(),
      builder: (context, student) => _content(context, student.fees),
    ),
  );

  Widget _content(BuildContext context, Fees fees) {
    if (fees.items.isEmpty) {
      return const EmptyState(
        icon: AppIcons.fees,
        title: 'Nessuna tassa',
        message: "Non ci sono pagamenti per quest'anno accademico.",
      );
    }

    final colors = context.colors;
    final due = fees.toPay > 0;
    final tint = due ? colors.amber : colors.emerald;
    final deadline = fees.nextDeadline;
    return StudentRefresh(
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: listPagePadding,
        children: [
          Appear(
            child: AppCard(
              tint: tint,
              child: MergeSemantics(
                child: Row(
                  children: [
                    AppIcon(AppIcons.fees, color: tint.foreground),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppText(
                            due
                                ? 'Da pagare: ${formatEuro(fees.toPay)}'
                                : 'Tutto pagato',
                            variant: AppTextVariant.bodyStrong,
                            color: tint.foreground,
                          ),
                          if (due && deadline.isNotEmpty)
                            AppText(
                              'Scadenza $deadline',
                              variant: AppTextVariant.bodySmall,
                              color: tint.foreground,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Appear(
            index: 1,
            child: AppTileGroup(
              label: fees.academicYear.isEmpty
                  ? 'Pagamenti'
                  : 'Anno accademico ${fees.academicYear}',
              children: [for (final fee in fees.items) _FeeTile(fee: fee)],
            ),
          ),
          if (fees.messages.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xl),
            Appear(
              index: 2,
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final (i, message) in fees.messages.indexed) ...[
                      if (i > 0) const SizedBox(height: AppSpacing.sm),
                      AppText(
                        message,
                        variant: AppTextVariant.bodySmall,
                        tone: AppTextTone.muted,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _FeeTile extends AppTile {
  _FeeTile({required Fee fee})
    : super(
        title: titleCase(fee.reason),
        subtitle: [
          if (fee.installment.isNotEmpty) 'Rata ${fee.installment}',
          if (fee.isPaid)
            fee.paymentDate.isEmpty ? 'Pagata' : 'Pagata il ${fee.paymentDate}'
          else
            'Da pagare',
        ].join(' · '),
        trailing: Builder(
          builder: (context) => AppBadge(
            label: formatEuro(fee.isPaid ? fee.due : fee.toPay),
            tint: fee.isPaid ? context.colors.emerald : context.colors.amber,
          ),
        ),
        showChevron: false,
      );
}
