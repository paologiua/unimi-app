import 'package:intl/intl.dart';
import 'package:unimi_app/models/curriculum_data.dart';

const _lowercaseWords = {
  'di',
  'e',
  'del',
  'della',
  'dei',
  'delle',
  'per',
  'in',
  'a',
  'da',
  'con',
  'il',
  'la',
  'lo',
  'le',
  'gli',
  'and',
  'of',
  'for',
  'the',
};

/// "ALGORITMI E STRUTTURE DATI II" → "Algoritmi e Strutture Dati II".
String titleCase(String text) {
  final words = text.trim().toLowerCase().split(RegExp(r'\s+'));
  return [
    for (final (i, w) in words.indexed)
      if (w.isEmpty)
        w
      else if (RegExp(r'^[ivx]+$').hasMatch(w) && w.length > 1)
        w.toUpperCase()
      else if (i > 0 && _lowercaseWords.contains(w))
        w
      else
        w[0].toUpperCase() + w.substring(1),
  ].join(' ');
}

final _average = NumberFormat('0.00', 'it');
final _integerish = NumberFormat('0.#', 'it');

/// 27.4 → "27,40"; 0 → "—" (no recorded exams yet).
String formatAverage(double value) => value <= 0 ? '—' : _average.format(value);

/// 42.0 → "42"; 7.5 → "7,5".
String formatCfu(double value) => _integerish.format(value);

/// The CFU of a course in the study plan, 0 if unreadable.
double cfuOf(CurriculumData course) =>
    double.tryParse(course.cfu.replaceAll(',', '.').trim()) ?? 0;

/// Total CFU of the study plan.
double plannedCfu(List<CurriculumData> curriculum) =>
    curriculum.fold(0, (sum, course) => sum + cfuOf(course));

/// The first name, for a friendly greeting.
String firstName(String fullName) {
  final parts = fullName.trim().split(RegExp(r'\s+'));
  return parts.isEmpty || parts.first.isEmpty ? '' : titleCase(parts.first);
}

final _euro = NumberFormat.currency(locale: 'it', symbol: '€');
final _euroWhole = NumberFormat.currency(
  locale: 'it',
  symbol: '€',
  decimalDigits: 0,
);

/// 200 → "200 €"; 12.5 → "12,50 €".
String formatEuro(double value) =>
    (value == value.roundToDouble() ? _euroWhole : _euro).format(value);

/// How far [day] is from [today], for exam countdowns: "Oggi", "Domani",
/// "Tra 5 giorni", or "" once it has passed.
String daysUntil(DateTime day, {DateTime? today}) {
  final now = today ?? DateTime.now();
  final days = DateTime(
    day.year,
    day.month,
    day.day,
  ).difference(DateTime(now.year, now.month, now.day)).inDays;
  return switch (days) {
    < 0 => '',
    0 => 'Oggi',
    1 => 'Domani',
    _ => 'Tra $days giorni',
  };
}
