import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../models/web_content.dart';

part 'unimi_service.g.dart';

@Riverpod(keepAlive: true)
class UnimiService extends _$UnimiService {
  HeadlessInAppWebView? _headlessWebView;
  bool _isInitialized = false;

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
        initialSettings: InAppWebViewSettings(
          useShouldOverrideUrlLoading: true,
          javaScriptEnabled: true,
        ),
        onWebViewCreated: (controller) {
          debugPrint('HeadlessInAppWebView creata');
        },
        onLoadStop: (controller, url) async {
          _extractHtml(controller);
        },
        onReceivedError: (controller, request, error) {
          state = WebContent.error('Errore caricamento: ${error.description}');
        },
      );

      await _headlessWebView!.run();
      _isInitialized = true;
      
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

  Future<void> _extractHtml(InAppWebViewController controller) async {
    try {
      final html = await controller.evaluateJavascript(
        source: "document.documentElement.outerHTML",
      );
      
      if (html is String) {
        state = WebContent.loaded(html);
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
      final result = await _headlessWebView?.webViewController?.evaluateJavascript(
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
}