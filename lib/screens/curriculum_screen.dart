import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:unimi_app/models/curriculum_data.dart';
import 'package:unimi_app/screens/widgets/student_data_builder.dart';

class CurriculumScreen extends ConsumerStatefulWidget {
  const CurriculumScreen({super.key});

  @override
  ConsumerState<CurriculumScreen> createState() => _CurriculumScreenState();
}

class _CurriculumScreenState extends ConsumerState<CurriculumScreen> {
  @override
  Widget build(BuildContext context) {
    return FScaffold(
      header: FHeader(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () => Navigator.pop(context),
              child: const Icon(CupertinoIcons.back, size: 24),
            ),
            const Text('Piano di studi', style: TextStyle(fontSize: 20.0)),
            const SizedBox(width: 44.0),
          ],
        ),
      ),
      content: StudentDataBuilder(
        builder: (context, student) => _buildContent(student.curriculum),
      ),
    );
  }

  Widget _buildContent(List<CurriculumData> data) {
    return ListView(
      padding: const EdgeInsets.all(5.0),
      children: [
        FTileGroup(
          children: [
            for (var course in data)
              FTile(
                prefixIcon: FAvatar(
                  image: const NetworkImage(''),
                  fallback: Text(
                    '${course.cfu} cfu',
                    style: const TextStyle(fontSize: 11.0),
                  ),
                ),
                title: Text(course.course),
                subtitle: Text(course.code),
              ),
          ],
        ),
        const SizedBox(height: 40.0),
      ],
    );
  }
}
