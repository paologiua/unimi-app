import 'profile_data.dart';
import 'curriculum_data.dart';
import 'career_data.dart';
import 'transcript.dart';

class StudentData {
  final ProfileData profile;
  final List<CurriculumData> curriculum;
  final CareerData career;
  final Transcript transcript;

  StudentData({
    required this.profile,
    required this.curriculum,
    required this.career,
    this.transcript = Transcript.empty,
  });

  /// The official weighted average when the transcript has it, otherwise the
  /// plain average from the home page.
  double get average => hasWeightedAverage
      ? transcript.weightedAverage
      : career.votesAverage;

  bool get hasWeightedAverage => transcript.weightedAverage > 0;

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
