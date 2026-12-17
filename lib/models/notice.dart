/// A notice from the university ("Avvisi - studenti").
class Notice {
  const Notice({required this.title, this.body = '', this.url = ''});

  final String title;
  final String body;

  /// Link to the full notice, empty if there is none.
  final String url;
}

/// The full text of a notice, from its page on www.unimi.it.
class NoticeDetail {
  const NoticeDetail({
    required this.title,
    this.date = '',
    this.paragraphs = const [],
  });

  final String title;

  /// As written on the page, e.g. "Venerdì, 4 Dicembre, 2026".
  final String date;
  final List<String> paragraphs;
}
