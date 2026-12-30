import 'package:flutter_test/flutter_test.dart';
import 'package:riseon/main.dart';

void main() {
  test('date keys use stable local calendar format', () {
    expect(dateKey(DateTime(2026, 12, 26)), '2026-12-26');
    expect(dateKey(DateTime(2027, 1, 2)), '2027-01-02');
  });
}
