import 'package:beautiful_soup_dart/beautiful_soup.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

class UnimiRepository {
  UnimiRepository();

  late final InAppWebViewController webViewController;
  String? html;
  BeautifulSoup? bs;

  void init(webViewController) {
    this.webViewController = webViewController;
  }

  Future<dynamic> login(String username, String password) async {
    webViewController.evaluateJavascript(source: """
document.getElementById("username").value = "$username";
document.getElementById("password").value = "$password";
document.querySelector('input[type="submit"]').click();
""");
  }

  setHtml(String? html) {
    this.html = html;
    if (html != null) bs = BeautifulSoup(html);
  }
}
