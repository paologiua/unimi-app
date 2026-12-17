import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../models/web_content.dart';

part 'unimi_service.g.dart';

@Riverpod(keepAlive: true)
class UnimiService extends _$UnimiService {
  HeadlessInAppWebView? _headlessWebView;
  bool _isInitialized = false;

  Completer onLoadStartCompleter = Completer<void>();
  Completer onLoadStopCompleter = Completer<void>();

  @override
  WebContent build() {
    ref.onDispose(() {
      _disposeWebView();
    });
    return WebContent.initial();
  }

  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      _headlessWebView = HeadlessInAppWebView(
        initialUrlRequest: URLRequest(
          url: WebUri("https://unimia.unimi.it"),
        ),
        initialSettings: InAppWebViewSettings(
          javaScriptEnabled: true,
        ),
        onWebViewCreated: (controller) {
          debugPrint('HeadlessInAppWebView creata');
        },
        onLoadStart: (controller, url) {
          if (!onLoadStartCompleter.isCompleted) {
            onLoadStartCompleter.complete();
          }
          // Replace the stop completer only if it belongs to a finished load,
          // so callers already awaiting it are not left hanging.
          if (onLoadStopCompleter.isCompleted) {
            onLoadStopCompleter = Completer<void>();
          }
        },
        onLoadStop: (controller, url) async {
          print('Caricamento completato: $url');
          await _extractHtml(controller, url != null ? url.toString() : '');
          if (!onLoadStopCompleter.isCompleted) {
            onLoadStopCompleter.complete();
          }
        },
        onReceivedError: (controller, request, error) {
          state = WebContent.error('Errore caricamento: ${error.description}');
        },
      );

      await _headlessWebView!.run();
      await onLoadStopCompleter.future;
      _isInitialized = true;
      print('_isInitialized');
    } catch (e) {
      state = WebContent.error('Errore inizializzazione WebView: $e');
    }
  }

  Future<void> loadUrl(String url) async {
    if (!_isInitialized) {
      await initialize();
    }

    state = state.copyWith(isLoaded: false);

    try {
      await _headlessWebView?.webViewController?.loadUrl(
        urlRequest: URLRequest(url: WebUri(url)),
      );
    } catch (e) {
      state = WebContent.error('Errore caricamento URL: $e');
    }
  }

  Future<void> loadHtmlString(String htmlContent) async {
    if (!_isInitialized) {
      await initialize();
    }

    state = state.copyWith(isLoaded: false);

    try {
      await _headlessWebView?.webViewController?.loadData(
        data: htmlContent,
        mimeType: 'text/html',
        encoding: 'UTF-8',
      );
    } catch (e) {
      state = WebContent.error('Errore caricamento HTML: $e');
    }
  }

  Future<void> _extractHtml(InAppWebViewController controller, String url) async {
    try {
      final html = await controller.getHtml();

      if (html is String) {
        state = WebContent.loaded(html, url);
      }
    } catch (e) {
      state = WebContent.error('Errore estrazione HTML: $e');
    }
  }

  Future<String?> executeJavaScript(String script) async {
    if (!_isInitialized) {
      await initialize();
    }

    try {
      final result =
          await _headlessWebView?.webViewController?.evaluateJavascript(
        source: script,
      );
      return result?.toString();
    } catch (e) {
      state = state.copyWith(error: 'Errore esecuzione JavaScript: $e');
      return null;
    }
  }

  void _disposeWebView() async {
    if (_headlessWebView != null) {
      await _headlessWebView!.dispose();
      _headlessWebView = null;
      _isInitialized = false;
    }
  }

  Future<void> login(String username, String password) async {
    if (!state.url.contains("https://cas.unimi.it/login")) {
      return Future.error("The current page is not the login page.");
    }

    // Fresh completers so we wait for the navigation triggered by the submit.
    onLoadStartCompleter = Completer<void>();
    onLoadStopCompleter = Completer<void>();

    await executeJavaScript("""
      document.getElementById("username").value = "$username";
      document.getElementById("password").value = "$password";
      document.querySelector('input[type="submit"]').click();
    """);
    print('executeJavaScript');
    await onLoadStartCompleter.future;
    print('onLoadStartCompleter ${state.url}');
    await onLoadStopCompleter.future;
    print('onLoadStopCompleter ${state.url}');
  }
}
