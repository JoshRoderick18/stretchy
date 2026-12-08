import 'package:flutter_test/flutter_test.dart';
import 'package:stretchy/home/spanish_date.dart';

void main() {
  test('writes the weekday, the day and the month in Spanish', () {
    expect(longSpanishDate(DateTime(2026, 12, 7)), 'Lunes 7 de diciembre');
    expect(longSpanishDate(DateTime(2027, 1, 3)), 'Domingo 3 de enero');
    expect(longSpanishDate(DateTime(2027, 3, 17)), 'Miércoles 17 de marzo');
  });
}
