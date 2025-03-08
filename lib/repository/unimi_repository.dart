import 'package:beautiful_soup_dart/beautiful_soup.dart';
import 'package:unimi_app/services/local_storage_service.dart';
import 'package:unimi_app/services/unimi_service.dart';
import 'package:dio/dio.dart';
import 'dart:developer';
import 'dart:convert';
import 'package:http/http.dart' as http;

class UnimiRepository {
  final UnimiService unimiService = UnimiService();
  final LocalStorageService localStorage = LocalStorageService();

  Future<dynamic> login(String username, String password) async {
    http.Response response = await unimiService.getLoginPage();

    BeautifulSoup bs = BeautifulSoup(response.body);
    // inspect(response);

    // Iterable<Bs4Element> inputs =
    //     bs.findAll('input').where((element) => element['name'] != null && element['value'] != null);
    Iterable<Bs4Element> inputs = bs
        .findAll("*", attrs: {'name': true})
        .where((element) => element['name'] != null)
        .where((element) =>
            (element.name == "input" && element['value'] != null) ||
            element.name == "select");

    Map<String, String> body = {
      for (Bs4Element el in inputs) el['name']!: el['value'] ?? ""
    };

    Iterable<Bs4Element> options = inputs
            .firstWhere((element) => element.name == "select" && element['name'] == 'selTipoUtente')
            .findAll('option')
            .where((element) => element['value'] != null);

    Map<String?, String?> userTypes = {
      for (Bs4Element el in options) el.innerHtml: el['value']
    };

    body['username'] = username;
    body['password'] = password;

    // studenti.unimi.it => S
    // unimi.it => P
    // guest.unimi.it => G
    // filarete.unimi.it => F
    // esterno registrato => E
    body['selTipoUtente'] = userTypes['@${username.split('@')[1]}'] ??
        userTypes["esterno registrato"] ??
        "E";

    // log(Uri(queryParameters: body).query);

    http.Response _response = await unimiService.login(body);

    // inspect(_response);
    // _response.headers.forEach((key, values) {
    //   print('$key: ${values.join(', ')}');
    // });
    // print("REDIRECTS:");
    // _response.redirects.forEach((redirect) {
    //   print(redirect.location);
    // });
    // print("EXTRA:");
    // _response.extra.forEach((key, values) {
    //   print('$key: ${values.join(', ')}');
    // });
    // inspect(_response);
    // for (var h in _response.headers.entries) {
    //   log('${h.key}: ${h.value}');
    // }

    // http.Response res = await unimiService.getData();
    // log(res.headers['set-cookie'] ?? '');
  }
}
