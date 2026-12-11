import 'package:flutter_test/flutter_test.dart';

import 'package:diploma_assistant/core/models.dart';
import 'package:diploma_assistant/core/utils.dart';

void main() {
  test('الدورات الست بالترتيب', () {
    expect(defaultCourseNames.length, 6);
    expect(defaultCourseNames.first, 'مقدمة في الحاسوب مع الويندوز');
    expect(defaultCourseNames.last, 'الإنترنت');
  });

  test('حالة الدورة حسب التاريخ', () {
    const c = Course(
      id: 1,
      cohortId: 1,
      idx: 1,
      name: 'x',
      startDate: '2026-01-01',
      endDate: '2026-01-10',
    );
    expect(c.statusAt(DateTime(2025, 12, 31)), CourseStatus.upcoming);
    expect(c.statusAt(DateTime(2026, 1, 5)), CourseStatus.running);
    expect(c.statusAt(DateTime(2026, 1, 11)), CourseStatus.finished);
    const u = Course(id: 2, cohortId: 1, idx: 2, name: 'y');
    expect(u.statusAt(DateTime(2026, 1, 5)), CourseStatus.unscheduled);
  });

  test('تحويل الأرقام العربية', () {
    expect(toWesternDigits('٠١٢٣٤٥٦٧٨٩'), '0123456789');
    expect(toWesternDigits('77٧١٢'), '77712');
  });
}
