import 'package:flutter/material.dart';
import 'package:unimi_app/screens/curriculum_screen.dart';
import 'package:unimi_app/screens/main_screen.dart';
import 'package:unimi_app/screens/personal_data_screen.dart';
import 'package:unimi_app/screens/splash_screen.dart';

final Map<String, WidgetBuilder> routes = {
  '/splash': (context) => const SplashScreen(),
  '/main': (context) => const MainScreen(),
  '/personal-data': (context) => const PersonalDataScreen(),
  '/curriculum': (context) => const CurriculumScreen(),
};
