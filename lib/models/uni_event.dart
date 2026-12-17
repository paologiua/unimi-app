/// A lab, seminar or other activity the student can register for.
class UniEvent {
  const UniEvent({
    required this.title,
    this.date = '',
    this.place = '',
    this.registrationFrom = '',
    this.registrationTo = '',
  });

  final String title;

  /// Dates are dd/MM/yyyy, as shown by unimia.
  final String date;
  final String place;
  final String registrationFrom;
  final String registrationTo;
}
