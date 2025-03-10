class WebContent {
  final String html;
  final bool isLoaded;
  final String? error;

  WebContent({
    required this.html,
    required this.isLoaded,
    this.error,
  });

  factory WebContent.initial() {
    return WebContent(
      html: '',
      isLoaded: false,
      error: null,
    );
  }

  factory WebContent.loaded(String html) {
    return WebContent(
      html: html,
      isLoaded: true,
      error: null,
    );
  }

  factory WebContent.error(String errorMessage) {
    return WebContent(
      html: '',
      isLoaded: false,
      error: errorMessage,
    );
  }

  WebContent copyWith({
    String? html,
    bool? isLoaded,
    String? error,
  }) {
    return WebContent(
      html: html ?? this.html,
      isLoaded: isLoaded ?? this.isLoaded,
      error: error ?? this.error,
    );
  }
}