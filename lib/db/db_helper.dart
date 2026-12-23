import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/student.dart';
import '../models/attendance.dart';

class DBHelper {
  static final DBHelper instance = DBHelper._init();
  static Database? _db;

  DBHelper._init();

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB('tuition.db');
    return _db!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE students (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        contact TEXT,
        daysPerWeek INTEGER NOT NULL,
        chosenDays TEXT NOT NULL,
        timeSlot TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE attendance (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        studentId INTEGER NOT NULL,
        date TEXT NOT NULL,
        present INTEGER NOT NULL,
        FOREIGN KEY (studentId) REFERENCES students(id)
      )
    ''');
  }

  // Students
  Future<int> addStudent(Student s) async {
    final db = await database;
    return await db.insert('students', s.toMap());
  }

  Future<List<Student>> getStudents() async {
    final db = await database;
    final maps = await db.query('students', orderBy: 'name ASC');
    return maps.map((m) => Student.fromMap(m)).toList();
  }

  Future<int> updateStudent(Student s) async {
    final db = await database;
    return await db.update(
      'students',
      s.toMap(),
      where: 'id = ?',
      whereArgs: [s.id],
    );
  }

  Future<int> deleteStudent(int id) async {
    final db = await database;
    await db.delete('attendance', where: 'studentId = ?', whereArgs: [id]);
    return await db.delete('students', where: 'id = ?', whereArgs: [id]);
  }

  // Attendance
  Future<int> markAttendance(AttendanceRecord record) async {
    final db = await database;
    final existing = await db.query(
      'attendance',
      where: 'studentId = ? AND date = ?',
      whereArgs: [record.studentId, record.date],
    );
    if (existing.isNotEmpty) {
      return await db.update(
        'attendance',
        record.toMap(),
        where: 'studentId = ? AND date = ?',
        whereArgs: [record.studentId, record.date],
      );
    }
    return await db.insert('attendance', record.toMap());
  }

  Future<List<AttendanceRecord>> getAttendanceForDate(String date) async {
    final db = await database;
    final maps = await db.query(
      'attendance',
      where: 'date = ?',
      whereArgs: [date],
    );
    return maps.map((m) => AttendanceRecord.fromMap(m)).toList();
  }

  Future<Map<int, double>> getAttendancePercentages() async {
    final db = await database;
    final students = await getStudents();
    Map<int, double> percentages = {};
    for (final s in students) {
      final total = Sqflite.firstIntValue(
        await db.rawQuery(
          'SELECT COUNT(*) FROM attendance WHERE studentId = ?',
          [s.id],
        ),
      );
      final present = Sqflite.firstIntValue(
        await db.rawQuery(
          'SELECT COUNT(*) FROM attendance WHERE studentId = ? AND present = 1',
          [s.id],
        ),
      );
      percentages[s.id!] = (total == null || total == 0)
          ? 0
          : (present! / total * 100);
    }
    return percentages;
  }
}
