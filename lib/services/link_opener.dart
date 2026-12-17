import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:url_launcher/url_launcher.dart';

part 'link_opener.g.dart';

/// Opens web links (pages, PDF attachments) outside the app's own screens.
abstract interface class LinkOpener {
  /// Returns false if [url] is not a web or mail link, or could not be opened.
  Future<bool> open(String url);
}

/// Opens links in a browser shown over the app (Safari View Controller on
/// iOS, Custom Tabs on Android), falling back to the default browser.
class UrlLauncherLinkOpener implements LinkOpener {
  const UrlLauncherLinkOpener();

  static const _allowedSchemes = {'https', 'http', 'mailto'};

  @override
  Future<bool> open(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null || !_allowedSchemes.contains(uri.scheme)) return false;
    try {
      final web = uri.scheme.startsWith('http');
      if (web && await launchUrl(uri, mode: LaunchMode.inAppBrowserView)) {
        return true;
      }
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}

@Riverpod(keepAlive: true)
LinkOpener linkOpener(Ref ref) => const UrlLauncherLinkOpener();
