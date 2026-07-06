import 'package:edu_app/utils/progress_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('coursePercentComplete', () {
    test('returns 0 when total lessons is 0', () {
      expect(coursePercentComplete(3, 0), 0.0);
    });

    test('computes percentage from completed lessons', () {
      expect(coursePercentComplete(1, 4), 25.0);
      expect(coursePercentComplete(4, 4), 100.0);
    });
  });
}
