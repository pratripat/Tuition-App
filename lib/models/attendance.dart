class AttendanceRecord {
  final int? id;
  final int studentId;
  final String date; // stored as "yyyy-MM-dd"
  final bool present;

  AttendanceRecord({
    this.id,
    required this.studentId,
    required this.date,
    required this.present,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'studentId': studentId,
    'date': date,
    'present': present ? 1 : 0,
  };

  factory AttendanceRecord.fromMap(Map<String, dynamic> map) =>
      AttendanceRecord(
        id: map['id'],
        studentId: map['studentId'],
        date: map['date'],
        present: map['present'] == 1,
      );
}
