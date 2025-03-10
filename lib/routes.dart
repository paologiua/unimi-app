import 'package:flutter/material.dart';
import 'package:unimi_app/screens/home_screen.dart';
import 'package:unimi_app/screens/splash_screen.dart';

final Map<String, WidgetBuilder> routes = {
  '/home': (context) => const HomeScreen(),
  '/splash': (context) => const SplashScreen(),
};