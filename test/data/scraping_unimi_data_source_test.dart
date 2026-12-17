import 'dart:convert';
import 'dart:typed_data';

import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unimi_app/data/scraping/scraping_unimi_data_source.dart';
import 'package:unimi_app/data/unimi_data_source.dart';

import 'unimi_html_parser_test.dart'
    show bookingsHtml, careerHtml, homeHtml, noticeHtml, noticeListHtml;

/// Answers each URL from a map. Unknown URLs fail like a network error.
class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.respond);

  final ResponseBody Function(Uri uri) respond;
  final requested = <Uri>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requested.add(options.uri);
    return respond(options.uri);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _page(String html) => ResponseBody.fromString(
  html,
  200,
  headers: {
    Headers.contentTypeHeader: ['text/html; charset=utf-8'],
  },
);

ResponseBody _redirectToCas() => ResponseBody.fromBytes(
  utf8.encode(''),
  302,
  headers: {
    'location': ['${ScrapingUnimiDataSource.casLoginUrl}?service=x'],
  },
);

ScrapingUnimiDataSource _source(_FakeAdapter adapter) =>
    ScrapingUnimiDataSource(
      cookieJarFactory: () async => CookieJar(),
      dio: Dio()..httpClientAdapter = adapter,
    );

void main() {
  test('loads home, career tab and detailed bookings', () async {
    final adapter = _FakeAdapter((uri) {
      final url = uri.toString();
      if (url == ScrapingUnimiDataSource.homeUrl) return _page(homeHtml);
      if (url == ScrapingUnimiDataSource.careerUrl) return _page(careerHtml);
      if (url.contains('esami2.html')) return _page(bookingsHtml);
      if (url == ScrapingUnimiDataSource.noticesUrl) {
        return _page(noticeListHtml);
      }
      throw DioException(requestOptions: RequestOptions(path: url));
    });

    final data = await _source(adapter).fetchStudentData();

    expect(
      data.notices.map((n) => n.title),
      contains('Proroga immatricolazioni'),
    );

    expect(data.profile.name, 'Mario Rossi');
    expect(data.transcript.exams, hasLength(3));
    expect(data.bookings.first.time, '09:30');
    expect(adapter.requested.where((u) => u.path.contains('esami2.html')), [
      isA<Uri>().having(
        (u) => u.queryParameters['extended-view'],
        'extended-view',
        'true',
      ),
    ]);
  });

  test('keeps the booked course names if the detailed view fails', () async {
    final adapter = _FakeAdapter((uri) {
      final url = uri.toString();
      if (url == ScrapingUnimiDataSource.homeUrl) return _page(homeHtml);
      if (url == ScrapingUnimiDataSource.careerUrl) return _page(careerHtml);
      throw DioException(requestOptions: RequestOptions(path: url));
    });

    final data = await _source(adapter).fetchStudentData();

    expect(data.bookings.map((b) => b.course), [
      'ALGORITMI AVANZATI',
      'BASI DI DATI',
    ]);
    // www.unimi.it unreachable: the notices of the portal box are kept.
    expect(data.notices.map((n) => n.title), [
      'Chiusura biblioteche',
      'Graduatoria borse',
    ]);
  });

  test('downloads a notice page from www.unimi.it', () async {
    final adapter = _FakeAdapter((_) => _page(noticeHtml));

    final detail = await _source(adapter)
        .fetchNotice('https://www.unimi.it/it/archivio-avvisi/graduatoria');

    expect(detail.title, 'Graduatoria borse di studio');
    expect(adapter.requested.single.host, 'www.unimi.it');
  });

  test('refuses notice URLs outside www.unimi.it', () async {
    final adapter = _FakeAdapter((_) => _page(noticeHtml));
    final source = _source(adapter);

    for (final url in [
      'http://www.unimi.it/it/avviso',
      'https://unimia.unimi.it/portal/server.pt',
      'https://www.unimi.it.example.com/avviso',
      'not a url',
    ]) {
      await expectLater(source.fetchNotice(url), throwsArgumentError);
    }
    expect(adapter.requested, isEmpty);
  });

  test('reports an expired session unchanged', () async {
    final adapter = _FakeAdapter((uri) {
      if (uri.host == 'cas.unimi.it') return _page('<html>login</html>');
      return _redirectToCas();
    });

    await expectLater(
      _source(adapter).fetchStudentData(),
      throwsA(isA<SessionExpiredException>()),
    );
  });
}
