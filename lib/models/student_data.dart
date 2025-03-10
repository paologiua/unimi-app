import 'profile_data.dart';
import 'curriculum_data.dart';
import 'career_data.dart';

class StudentData {
  final ProfileData profile;
  final List<CurriculumData> curriculum;
  final CareerData career;

  StudentData({
    required this.profile,
    required this.curriculum,
    required this.career,
  });

  factory StudentData.fromMap(Map<String, dynamic> map) {
    return StudentData(
      profile: ProfileData.fromMap(map['profile'] ?? {}),
      curriculum: (map['curriculum'] as List)
          .map((item) => CurriculumData.fromMap(item))
          .toList(),
      career: CareerData.fromMap(map['career'] ?? {}),
    );
  }
}
