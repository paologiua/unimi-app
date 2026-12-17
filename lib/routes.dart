import 'package:flutter/widgets.dart';
import 'package:unimi_app/features/curriculum/curriculum_screen.dart';
import 'package:unimi_app/features/profile/personal_data_screen.dart';
import 'package:unimi_app/features/shell/main_shell.dart';
import 'package:unimi_app/features/splash/splash_screen.dart';
import 'package:unimi_app/features/transcript/transcript_screen.dart';

final Map<String, WidgetBuilder> routes = {
  '/splash': (context) => const SplashScreen(),
  '/main': (context) => const MainShell(),
  '/personal-data': (context) => const PersonalDataScreen(),
  '/curriculum': (context) => const CurriculumScreen(),
  '/transcript': (context) => const TranscriptScreen(),
};
