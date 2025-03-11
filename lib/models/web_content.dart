class WebContent {
  final String html;
  final String url;
  final bool isLoaded;
  final String? error;

  WebContent({
    required this.html,
    required this.url,
    required this.isLoaded,
    this.error,
  });

  factory WebContent.initial() {
    return WebContent(
      html: '',
      url: '',
      isLoaded: false,
      error: null,
    );
  }

  factory WebContent.loaded(String html, String url) {
    return WebContent(
      html: html,
      url: url,
      isLoaded: true,
      error: null,
    );
  }

  factory WebContent.error(String errorMessage) {
    return WebContent(
      html: '',
      url: '',
      isLoaded: false,
      error: errorMessage,
    );
  }

  WebContent copyWith({
    String? html,
    String? url,
    bool? isLoaded,
    String? error,
  }) {
    return WebContent(
      html: html ?? this.html,
      url: url ?? this.url,
      isLoaded: isLoaded ?? this.isLoaded,
      error: error ?? this.error,
    );
  }
}