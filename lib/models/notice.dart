/// A notice from the university ("Avvisi - studenti").
class Notice {
  const Notice({required this.title, this.body = '', this.url = ''});

  final String title;
  final String body;

  /// Link to the full notice, empty if there is none.
  final String url;
}
