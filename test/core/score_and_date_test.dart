import 'package:essay_trainer/core/utils/date_labels.dart';
import 'package:essay_trainer/core/utils/score_label.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('formatScore', () {
    test('keeps whole numbers clean and trims fractions to one decimal', () {
      expect(formatScore(20), '20');
      expect(formatScore(20.0), '20');
      expect(formatScore(20.46), '20.5');
      expect(formatScore(20.44), '20.4');
    });

    test('never crashes on a non-finite stored score', () {
      expect(formatScore(double.nan), '—');
      expect(formatScore(double.infinity), '—');
      expect(formatScore(double.negativeInfinity), '—');
    });
  });

  group('formatUpdatedAt', () {
    test('labels today and yesterday relatively', () {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day, 9, 5);
      expect(formatUpdatedAt(today), '今天 09:05');

      final yesterday = today.subtract(const Duration(days: 1));
      expect(formatUpdatedAt(yesterday), startsWith('昨天 '));
    });

    test('keeps older dates absolute', () {
      final old = DateTime(2020, 3, 4, 10, 30);
      expect(formatUpdatedAt(old), '2020年3月4日');
    });
  });
}
