import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'models.dart';

/// قاعدة البيانات المحلية (SQLite) — كل البيانات على الجوال فقط.
class AppDb {
  AppDb._();
  static final AppDb instance = AppDb._();

  Database? _db;

  /// ترتيب الجداول يراعي العلاقات (الأب قبل الابن) وتُستخدم للنسخ الاحتياطي.
  static const List<String> tables = <String>[
    'cohorts',
    'students',
    'courses',
    'settings',
  ];

  Future<Database> get db async => _db ??= await _open();

  Future<Database> _open() async {
    final dir = await getDatabasesPath();
    return openDatabase(
      p.join(dir, 'diploma_assistant.db'),
      version: 1,
      onConfigure: (d) async {
        await d.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (d, v) async {
        await d.execute('''
          CREATE TABLE cohorts(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            created_at TEXT NOT NULL
          )''');
        await d.execute('''
          CREATE TABLE students(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            cohort_id INTEGER NOT NULL REFERENCES cohorts(id) ON DELETE CASCADE,
            number INTEGER NOT NULL,
            name TEXT NOT NULL,
            phone TEXT NOT NULL DEFAULT '',
            notes TEXT NOT NULL DEFAULT ''
          )''');
        await d.execute(
            'CREATE INDEX idx_students_cohort ON students(cohort_id)');
        await d.execute('''
          CREATE TABLE courses(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            cohort_id INTEGER NOT NULL REFERENCES cohorts(id) ON DELETE CASCADE,
            idx INTEGER NOT NULL,
            name TEXT NOT NULL,
            start_date TEXT,
            end_date TEXT,
            lectures INTEGER NOT NULL DEFAULT 0
          )''');
        await d.execute(
            'CREATE INDEX idx_courses_cohort ON courses(cohort_id)');
        await d.execute('''
          CREATE TABLE settings(
            key TEXT PRIMARY KEY,
            value TEXT NOT NULL
          )''');
      },
    );
  }

  // ---------------- الدفعات ----------------

  Future<List<Cohort>> cohorts() async {
    final d = await db;
    final rows = await d.query('cohorts', orderBy: 'id ASC');
    return rows.map(Cohort.fromMap).toList();
  }

  /// يضيف دفعة جديدة مع دوراتها الست الافتراضية.
  Future<int> addCohort(String name) async {
    final d = await db;
    return d.transaction<int>((txn) async {
      final id = await txn.insert('cohorts', <String, Object?>{
        'name': name,
        'created_at': DateTime.now().toIso8601String(),
      });
      final batch = txn.batch();
      for (var i = 0; i < defaultCourseNames.length; i++) {
        batch.insert('courses', <String, Object?>{
          'cohort_id': id,
          'idx': i + 1,
          'name': defaultCourseNames[i],
          'lectures': 0,
        });
      }
      await batch.commit(noResult: true);
      return id;
    });
  }

  Future<void> renameCohort(int id, String name) async {
    final d = await db;
    await d.update('cohorts', <String, Object?>{'name': name},
        where: 'id = ?', whereArgs: <Object?>[id]);
  }

  Future<void> deleteCohort(int id) async {
    final d = await db;
    await d.delete('cohorts', where: 'id = ?', whereArgs: <Object?>[id]);
  }

  // ---------------- الطلاب ----------------

  Future<List<Student>> students(int cohortId) async {
    final d = await db;
    final rows = await d.query('students',
        where: 'cohort_id = ?',
        whereArgs: <Object?>[cohortId],
        orderBy: 'number ASC, id ASC');
    return rows.map(Student.fromMap).toList();
  }

  Future<void> insertStudent(Student s) async {
    final d = await db;
    await d.insert('students', s.toMap()..remove('id'));
  }

  Future<void> insertStudents(List<Student> list) async {
    final d = await db;
    final batch = d.batch();
    for (final s in list) {
      batch.insert('students', s.toMap()..remove('id'));
    }
    await batch.commit(noResult: true);
  }

  Future<void> updateStudent(Student s) async {
    final d = await db;
    await d.update('students', s.toMap()..remove('id'),
        where: 'id = ?', whereArgs: <Object?>[s.id]);
  }

  Future<void> deleteStudent(int id) async {
    final d = await db;
    await d.delete('students', where: 'id = ?', whereArgs: <Object?>[id]);
  }

  // ---------------- الدورات ----------------

  Future<List<Course>> courses(int cohortId) async {
    final d = await db;
    final rows = await d.query('courses',
        where: 'cohort_id = ?',
        whereArgs: <Object?>[cohortId],
        orderBy: 'idx ASC');
    return rows.map(Course.fromMap).toList();
  }

  Future<void> updateCourse({
    required int id,
    required String name,
    required String? startDate,
    required String? endDate,
    required int lectures,
  }) async {
    final d = await db;
    await d.update(
        'courses',
        <String, Object?>{
          'name': name,
          'start_date': startDate,
          'end_date': endDate,
          'lectures': lectures,
        },
        where: 'id = ?',
        whereArgs: <Object?>[id]);
  }

  // ---------------- الإعدادات ----------------

  Future<Map<String, String>> allSettings() async {
    final d = await db;
    final rows = await d.query('settings');
    return <String, String>{
      for (final r in rows) r['key'] as String: r['value'] as String,
    };
  }

  Future<void> setSetting(String key, String value) async {
    final d = await db;
    await d.insert('settings', <String, Object?>{'key': key, 'value': value},
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  // ---------------- النسخ الاحتياطي ----------------

  Future<Map<String, Object?>> exportAll() async {
    final d = await db;
    final out = <String, Object?>{};
    for (final t in tables) {
      out[t] = await d.query(t);
    }
    return <String, Object?>{
      'app': 'diploma_assistant',
      'schema': 1,
      'exported_at': DateTime.now().toIso8601String(),
      'tables': out,
    };
  }

  /// يستبدل كل البيانات الحالية بمحتوى النسخة الاحتياطية.
  Future<void> importAll(Map<String, dynamic> data) async {
    if (data['app'] != 'diploma_assistant') {
      throw const FormatException('ملف النسخة الاحتياطية غير صالح');
    }
    final t = data['tables'];
    if (t is! Map) {
      throw const FormatException('ملف النسخة الاحتياطية تالف');
    }
    final d = await db;
    await d.transaction((txn) async {
      for (final name in tables.reversed) {
        await txn.delete(name);
      }
      for (final name in tables) {
        final rows = t[name];
        if (rows is! List) continue;
        for (final r in rows) {
          await txn.insert(
            name,
            Map<String, Object?>.from(r as Map),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      }
    });
  }
}
