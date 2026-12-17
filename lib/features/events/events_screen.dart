import 'package:flutter/widgets.dart';
import 'package:unimi_app/design_system/design_system.dart';
import 'package:unimi_app/features/shared/formatters.dart';
import 'package:unimi_app/features/shared/list_skeleton.dart';
import 'package:unimi_app/features/shared/student_data_view.dart';
import 'package:unimi_app/models/uni_event.dart';

/// Upcoming labs and seminars the student can register for.
class EventsScreen extends StatelessWidget {
  const EventsScreen({super.key});

  @override
  Widget build(BuildContext context) => AppScaffold(
    header: const AppDetailHeader(title: 'Laboratori e seminari'),
    body: StudentDataView(
      loading: (_) => const ListSkeleton(),
      builder: (context, student) => _content(context, student.events),
    ),
  );

  Widget _content(BuildContext context, List<UniEvent> events) {
    if (events.isEmpty) {
      return const EmptyState(
        icon: AppIcons.event,
        title: 'Nessun evento',
        message: 'Non ci sono laboratori o seminari in arrivo.',
      );
    }

    return StudentRefresh(
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: listPagePadding,
        children: [
          Appear(
            child: AppTileGroup(
              label: 'In arrivo',
              description:
                  'Per iscriverti usa la sezione Iscrizioni ai laboratori '
                  'di unimia.',
              children: [
                for (final (i, event) in events.indexed)
                  AppTile(
                    leading: AppIcon.tinted(
                      AppIcons.event,
                      tint: tintFor(context, i),
                    ),
                    title: titleCase(event.title),
                    subtitle: _details(event),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _details(UniEvent event) => [
    [
      if (event.date.isNotEmpty) event.date,
      if (event.place.isNotEmpty) titleCase(event.place),
    ].join(' · '),
    if (event.registrationFrom.isNotEmpty)
      'Iscrizioni dal ${event.registrationFrom} al ${event.registrationTo}',
  ].where((line) => line.isNotEmpty).join('\n');
}
