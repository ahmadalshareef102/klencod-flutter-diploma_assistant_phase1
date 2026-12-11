/// أسماء الدورات الست للدبلوم بالترتيب.
const List<String> defaultCourseNames = <String>[
  'مقدمة في الحاسوب مع الويندوز',
  'الوورد',
  'الإكسل',
  'الباوربوينت',
  'الإكسس',
  'الإنترنت',
];

class Cohort {
  final int id;
  final String name;

  const Cohort({required this.id, required this.name});

  factory Cohort.fromMap(Map<String, Object?> m) =>
      Cohort(id: m['id'] as int, name: m['name'] as String);
}

class Student {
  final int? id;
  final int cohortId;
  final int number;
  final String name;
  final String phone;
  final String notes;

  const Student({
    this.id,
    required this.cohortId,
    required this.number,
    required this.name,
    this.phone = '',
    this.notes = '',
  });

  factory Student.fromMap(Map<String, Object?> m) => Student(
        id: m['id'] as int,
        cohortId: m['cohort_id'] as int,
        number: m['number'] as int,
        name: m['name'] as String,
        phone: (m['phone'] as String?) ?? '',
        notes: (m['notes'] as String?) ?? '',
      );

  Map<String, Object?> toMap() => <String, Object?>{
        if (id != null) 'id': id,
        'cohort_id': cohortId,
        'number': number,
        'name': name,
        'phone': phone,
        'notes': notes,
      };
}

enum CourseStatus { unscheduled, upcoming, running, finished }

class Course {
  final int id;
  final int cohortId;
  final int idx;
  final String name;
  final String? startDate;
  final String? endDate;
  final int lectures;

  const Course({
    required this.id,
    required this.cohortId,
    required this.idx,
    required this.name,
    this.startDate,
    this.endDate,
    this.lectures = 0,
  });

  factory Course.fromMap(Map<String, Object?> m) => Course(
        id: m['id'] as int,
        cohortId: m['cohort_id'] as int,
        idx: m['idx'] as int,
        name: m['name'] as String,
        startDate: m['start_date'] as String?,
        endDate: m['end_date'] as String?,
        lectures: (m['lectures'] as int?) ?? 0,
      );

  CourseStatus statusAt(DateTime now) {
    final s = startDate == null ? null : DateTime.tryParse(startDate!);
    final e = endDate == null ? null : DateTime.tryParse(endDate!);
    if (s == null && e == null) return CourseStatus.unscheduled;
    final today = DateTime(now.year, now.month, now.day);
    if (s != null && today.isBefore(s)) return CourseStatus.upcoming;
    if (e != null && today.isAfter(e)) return CourseStatus.finished;
    return CourseStatus.running;
  }
}
