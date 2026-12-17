import 'package:unimi_app/services/link_opener.dart';

/// Records the links the app asks to open, for tests.
class FakeLinkOpener implements LinkOpener {
  FakeLinkOpener({this.succeeds = true});

  /// What [open] returns.
  bool succeeds;
  final opened = <String>[];

  @override
  Future<bool> open(String url) async {
    opened.add(url);
    return succeeds;
  }
}
