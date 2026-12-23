import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../db/db_helper.dart';
import '../models/student.dart';
import '../models/attendance.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  DateTime _selectedDate = DateTime.now();
  List<Student> _students = [];
  Map<int, bool> _attendanceMap = {};

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final students = await DBHelper.instance.getStudents();
    final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate);
    final records = await DBHelper.instance.getAttendanceForDate(dateStr);

    final map = <int, bool>{};
    for (final s in students) {
      final record = records.where((r) => r.studentId == s.id).firstOrNull;
      map[s.id!] = record?.present ?? false;
    }

    setState(() {
      _students = students;
      _attendanceMap = map;
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2024),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
      _loadData();
    }
  }

  Future<void> _toggleAttendance(int studentId, bool present) async {
    final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate);
    await DBHelper.instance.markAttendance(
      AttendanceRecord(studentId: studentId, date: dateStr, present: present),
    );
    setState(() => _attendanceMap[studentId] = present);
  }

  @override
  Widget build(BuildContext context) {
    final dateLabel = DateFormat('EEE, dd MMM yyyy').format(_selectedDate);
    final presentCount = _attendanceMap.values.where((v) => v).length;

    return Scaffold(
      appBar: AppBar(title: const Text('Attendance'), centerTitle: true),
      body: Column(
        children: [
          // Date picker bar
          InkWell(
            onTap: _pickDate,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              color: Theme.of(context).colorScheme.primaryContainer,
              child: Row(
                children: [
                  const Icon(Icons.calendar_today, size: 18),
                  const SizedBox(width: 10),
                  Text(
                    dateLabel,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '$presentCount / ${_students.length} present',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_drop_down),
                ],
              ),
            ),
          ),
          // Student list
          Expanded(
            child: _students.isEmpty
                ? const Center(child: Text('No students added yet.'))
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: _students.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, i) {
                      final s = _students[i];
                      final present = _attendanceMap[s.id!] ?? false;
                      return Card(
                        color: present ? Colors.green.shade50 : null,
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: present
                                ? Colors.green
                                : Colors.grey.shade300,
                            child: Text(
                              s.name[0].toUpperCase(),
                              style: TextStyle(
                                color: present ? Colors.white : Colors.black54,
                              ),
                            ),
                          ),
                          title: Text(
                            s.name,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(s.timeSlot),
                          trailing: Switch(
                            value: present,
                            onChanged: (val) => _toggleAttendance(s.id!, val),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
