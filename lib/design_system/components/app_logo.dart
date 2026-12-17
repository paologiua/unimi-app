import 'package:flutter/widgets.dart';

import '../theme/app_theme.dart';

/// The unimia wordmark. In dark mode it is drawn in the foreground colour,
/// because the original grey and navy disappear on a dark background.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.height = 28});

  final double height;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final image = Image.asset('assets/images/logo.png', height: height, semanticLabel: 'unimia');
    if (!colors.isDark) return image;
    return ColorFiltered(
      colorFilter: ColorFilter.mode(colors.foreground, BlendMode.srcIn),
      child: image,
    );
  }
}
