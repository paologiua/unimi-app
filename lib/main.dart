import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:unimi_app/design_system/design_system.dart';
import 'package:unimi_app/l10n/app_localizations.dart';
import 'package:unimi_app/routes.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  runApp(const ProviderScope(child: UnimiApp()));
}

class UnimiApp extends StatelessWidget {
  const UnimiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'unimia',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.materialLight,
      darkTheme: AppTheme.materialDark,
      themeMode: ThemeMode.system,
      // forui follows the brightness Material resolved from the system.
      builder: (context, child) {
        final dark = Theme.of(context).brightness == Brightness.dark;
        final forui = dark ? AppTheme.forDark : AppTheme.forLight;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: forui.colors.systemOverlayStyle.copyWith(
            statusBarColor: const Color(0x00000000),
            systemNavigationBarColor: const Color(0x00000000),
            systemNavigationBarDividerColor: const Color(0x00000000),
          ),
          child: FTheme(data: forui, child: child!),
        );
      },
      localizationsDelegates: const [
        ...AppLocalizations.localizationsDelegates,
        ...FLocalizations.localizationsDelegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      routes: routes,
      initialRoute: '/splash',
    );
  }
}
