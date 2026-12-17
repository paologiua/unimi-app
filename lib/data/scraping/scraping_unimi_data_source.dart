import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:unimi_app/data/scraping/unimi_html_parser.dart';
import 'package:unimi_app/data/scraping/unimi_http_client.dart';
import 'package:unimi_app/data/unimi_data_source.dart';
import 'package:unimi_app/models/notice.dart';
import 'package:unimi_app/models/student_data.dart';

/// [UnimiDataSource] that logs in through the CAS form and scrapes the
/// unimia portal home page and "Carriera" tab.
class ScrapingUnimiDataSource implements UnimiDataSource {
  /// [dio] can be given to stub the network in tests.
  ScrapingUnimiDataSource({
    Future<CookieJar> Function()? cookieJarFactory,
    this._dio,
  }) : _cookieJarFactory = cookieJarFactory ?? _persistentCookieJar;

  static const casLoginUrl = 'https://cas.unimi.it/login';
  static const casLogoutUrl = 'https://cas.unimi.it/logout';
  static const serviceUrl = 'https://unimia.unimi.it/portal/server.pt';
  static const homeUrl =
      'https://unimia.unimi.it/portal/server.pt/community/unimia/207';

  /// Notices for enrolled students ("Studenti iscritti" profile).
  static const noticesUrl =
      'https://www.unimi.it/it/archivio-avvisi?field_rel_profilo_target_id=11';
  static const careerUrl =
      'https://unimia.unimi.it/portal/server.pt/community/unimia/207/carriera/8997';

  final Future<CookieJar> Function() _cookieJarFactory;
  final Dio? _dio;
  Future<UnimiHttpClient>? _client;

  /// Home page fetched by the last login/restore, reused by the first
  /// [fetchStudentData] to avoid downloading it twice.
  String? _cachedHomeHtml;

  /// Cookies survive app restarts, so the session can be restored.
  /// Credentials are never stored.
  static Future<CookieJar> _persistentCookieJar() async {
    final dir = await getApplicationSupportDirectory();
    return PersistCookieJar(storage: FileStorage('${dir.path}/cookies/'));
  }

  Future<UnimiHttpClient> get _http => _client ??= _cookieJarFactory().then(
    (jar) => UnimiHttpClient(cookieJar: jar, dio: _dio),
  );

  static bool _isCasLogin(Uri uri) => uri.toString().startsWith(casLoginUrl);

  @override
  Future<bool> restoreSession() async {
    final http = await _http;
    final response = await http.get(homeUrl);
    if (_isCasLogin(response.realUri)) return false;
    _cachedHomeHtml = response.data;
    return true;
  }

  @override
  Future<void> login(String username, String password) async {
    final http = await _http;
    _cachedHomeHtml = null;

    final loginPage = await http.get(
      casLoginUrl,
      queryParameters: {'service': serviceUrl},
    );
    final fields = UnimiHtmlParser.parseLoginFormFields(loginPage.data ?? '')
      ..['username'] = username
      ..['password'] = password;

    final response = await http.postForm(
      casLoginUrl,
      fields,
      headers: {
        'Origin': 'https://cas.unimi.it',
        'Referer': loginPage.realUri.toString(),
      },
    );

    if (_isCasLogin(response.realUri)) {
      throw UnimiHtmlParser.parseLoginError(response.data ?? '');
    }
    if (response.realUri.toString() == homeUrl) {
      _cachedHomeHtml = response.data;
    }
  }

  @override
  Future<StudentData> fetchStudentData() async {
    final cachedHome = _cachedHomeHtml;
    _cachedHomeHtml = null;

    // Pages are downloaded in parallel. Future.wait rethrows the first
    // error as is (record `.wait` would wrap it), so a
    // SessionExpiredException reaches the caller unchanged.
    final home = cachedHome != null
        ? Future.value(cachedHome)
        : _getPage(homeUrl);
    final [
      homeHtml,
      careerHtml,
      bookingsHtml,
      noticesHtml,
    ] = await Future.wait<String?>([
      home,
      _getPage(careerUrl),
      home.then(_getBookings),
      _getNotices(),
    ]);
    return UnimiHtmlParser.parseStudentData(
      homeHtml!,
      careerHtml: careerHtml,
      bookingsHtml: bookingsHtml,
      noticesHtml: noticesHtml,
    );
  }

  /// The notices for enrolled students on www.unimi.it, or null if the site
  /// can't be reached: the portal home page still has the first ones.
  Future<String?> _getNotices() async {
    try {
      final response = await (await _http).get(noticesUrl);
      final ok = (response.statusCode ?? 0) < 400;
      return ok ? response.data : null;
    } catch (_) {
      return null;
    }
  }

  /// The detailed exam registrations (dates, places), linked from [homeHtml].
  /// Null if unavailable: the home page still lists the exam names.
  Future<String?> _getBookings(String homeHtml) async {
    final url = UnimiHtmlParser.bookingsUrl(homeHtml);
    if (url == null) return null;
    try {
      return await _getPage(url);
    } on SessionExpiredException {
      rethrow;
    } catch (_) {
      return null;
    }
  }

  Future<String> _getPage(String url) async {
    final response = await (await _http).get(url);
    if (_isCasLogin(response.realUri)) throw const SessionExpiredException();
    return response.data ?? '';
  }

  @override
  Future<NoticeDetail> fetchNotice(String url) async {
    final uri = Uri.tryParse(url);
    // Only public notice pages: never send requests elsewhere.
    if (uri == null || uri.scheme != 'https' || uri.host != 'www.unimi.it') {
      throw ArgumentError.value(url, 'url', 'Not a www.unimi.it page');
    }
    final response = await (await _http).get(uri.toString());
    if ((response.statusCode ?? 0) >= 400) {
      throw StateError('Notice page returned ${response.statusCode}');
    }
    return UnimiHtmlParser.parseNoticeDetail(response.data ?? '');
  }

  @override
  Future<void> logout() async {
    final http = await _http;
    _cachedHomeHtml = null;
    try {
      await http.get(casLogoutUrl);
    } catch (_) {
      // Logging out locally is enough if the server can't be reached.
    }
    await http.clearCookies();
  }
}
