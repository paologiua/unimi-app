import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';

import 'package:http/http.dart' as http;

class Session {
  Map<String, Cookie> cookies = {};
  Map<String, String> headers = {
    'Content-Type': 'application/x-www-form-urlencoded',
    'User-Agent':
        'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36',
  };

  Future<http.Response> get(String url) async {
    print("Request url $url");
    var uri = Uri.parse(url);
    inspect(headers);
    http.Response response = await http.get(uri, headers: headers);
    inspect(response);
    log(response.headers["set-cookie"] ?? "");
    print("-------------");
    updateCookie(response);
    return redirect(response);
  }

  Future<http.Response> post(String url, dynamic data) async {
    print("Request url $url");
    var uri = Uri.parse(url);
    inspect(headers);
    http.Response response = await http.post(uri, body: data, headers: headers);
    inspect(response);
    log(response.headers["set-cookie"] ?? "");
    print("-------------");
    updateCookie(response);
    return redirect(response);
  }

  Future<http.Response> redirect(http.Response response) {
    String? location = response.headers['location'];
    if (response.statusCode == 302 && location != null) {
      return get(location);
    }
    return Future.value(response);
  }

  void updateCookie(http.Response response) {
    final regex = RegExp('(?:[^,]|, )+');
    Iterable<Match> rawCookies =
        regex.allMatches(response.headers['set-cookie'] ?? "");
    for (var rawCookie in rawCookies) {
      try {
        if (rawCookie.group(0) != null) {
          final cookie = Cookie.fromSetCookieValue(rawCookie.group(0)!);
          cookies[cookie.name] = cookie;
        }
      } on Exception {
        // the cookie might be invalid. do something or ignore it.
        continue;
      }
    }

		headers["cookie"] = getHttpCookiesAsString(cookies);
  }
	
	String getHttpCookiesAsString(Map<String, Cookie> cookies) {
   List<String> rawCookies = [];
   cookies.forEach((key, cookie) {
     rawCookies.add("${cookie.name}=${cookie.value}");
   });
   return rawCookies.join('; ');
 }
}

class UnimiService {
  Session session = Session();

  Future<http.Response> getLoginPage() async {
    return session.get(
        'https://cas.unimi.it/login?service=https://unimia.unimi.it/portal/server.pt');
  }

  Future<http.Response> login(body) async {
    String encodedData = body.entries
        .map((entry) =>
            '${Uri.encodeComponent(entry.key)}=${Uri.encodeComponent(entry.value)}')
        .join('&');

    return session.post('https://cas.unimi.it/login', encodedData);
  }
}
/*
class UnimiService {
  final dio = Dio();

  UnimiService() {
    // Usa un gestore dei cookie
    final cookieJar = CookieJar();
    dio.interceptors.add(CookieManager(cookieJar));

    dio.options.extra['withCredentials'] = true;
    dio.options.followRedirects = true;
    dio.options.maxRedirects = 5; // Numero massimo di redirect consentiti
    dio.options.validateStatus = (status) {
      // Permetti tutti i codici di stato, oppure specifica quelli validi
      return status != null && status < 500;
    };

    // (dio.httpClientAdapter as DefaultHttpClientAdapter).onHttpClientCreate = (client) {
    //   client.badCertificateCallback = (cert, host, port) => true;
    //   return client;
    // };
    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        print('Richiesta: ${options.uri}');
        return handler.next(options);
      },
      onResponse: (response, handler) {
        print('Risposta: ${response.statusCode} - ${response.headers}');
        inspect(response);
        return handler.next(response);
      },
    ));
  }

  Future<Response> getLoginPage() async {
    final queryParameters = {
      'service': 'https://unimia.unimi.it/portal/server.pt'
    };
    return await dio.get('https://cas.unimi.it/login',
        queryParameters: queryParameters);
  }

  Future<Response> login(body) async {
    String encodedData = body.entries
        .map((entry) =>
            '${Uri.encodeComponent(entry.key)}=${Uri.encodeComponent(entry.value)}')
        .join('&');

    var response = await dio.post(
      'https://cas.unimi.it/login',
      data: encodedData,
      options: Options(
        followRedirects: true,
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
          'User-Agent': 'curl/8.7.1',
          'Accept': '*//*',
        },
      ),
    );

    // String? setCookie;
    // response.headers.forEach((key, values) {
    //   if (key == 'set-cookie') {
    //     setCookie = values[0];
    //   }
    // });
    // String jsessionid = (setCookie ?? "")
    // 	.split("JSESSIONID=").last
    // 	.split(";").first;

    return response;
  }

  // Future<Response> postLogin(body) async {
  //   String encodedData = body.entries
  //     .map((entry) => '${Uri.encodeComponent(entry.key)}=${Uri.encodeComponent(entry.value)}')
  //     .join('&');

  //   var response = await dio.post(
  //     'https://cas.unimi.it/login',
  //     data: encodedData,
  //     options: Options(
  //       headers: {
  //         'Content-Type': 'application/x-www-form-urlencoded',
  //         'User-Agent': 'curl/8.7.1',
  //         'Accept': '*//*',
  //       },
  //     ),
  //   );

  //   String? location;
  //   response.headers.forEach((key, values) {
  //     if (key == 'location') {
  //       location = values[0];
  //     }
  //   });

  //   // return location != null ? await dio.post(location!) : response;
  // 	response = await dio.post(location!);

  //   String? setCookie;
  //   response.headers.forEach((key, values) {
  //     if (key == 'set-cookie') {
  //       setCookie = values[0];
  //     }
  //   });
  // 	String jsessionid = (setCookie ?? "")
  // 		.split("JSESSIONID=")[1]
  // 		.split(";")[0];

  // 	print("JSESSIONID = $jsessionid");

  // 	while (location != null) {
  // 		var oldLocation = location;
  // 		location = null;
  // 		response.headers.forEach((key, values) {
  // 			if (key == 'location') {
  // 				location = values[0];
  // 			}
  // 		});

  // 		if (location == null || oldLocation == location) {
  // 			print("STOP: $location");
  // 			break ;
  // 		}

  // 		print("LOCATION = $location");

  // 		response = await dio.post(
  // 			location!,
  // 			options: Options(
  // 				headers: {
  // 					'Cookie': 'JSESSIONID=$jsessionid',
  // 				},
  // 			),
  // 		);
  // 	}

  // 	return response;
  // }

  Future<Response> getData(jsessionid) async {
    return await dio.get(
      'https://unimia.unimi.it/portal/server.pt/gateway/PTARGS_6_0_212_207_8993_43/',
      options: Options(
        headers: {
          'Cookie': 'JSESSIONID=$jsessionid',
        },
      ),
    );
  }
}
*/