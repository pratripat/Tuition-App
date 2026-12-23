import 'package:flutter/material.dart';
import '../db/db_helper.dart';
import '../models/student.dart';

class StudentsScreen extends StatefulWidget {
  const StudentsScreen({super.key});

  @override
  State<StudentsScreen> createState() => _StudentsScreenState();
}

class _StudentsScreenState extends State<StudentsScreen> {
  List<Student> _students = [];

  final List<String> _allDays = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  @override
  void initState() {
    super.initState();
    _loadStudents();
  }

  Future<void> _loadStudents() async {
    final students = await DBHelper.instance.getStudents();
    setState(() => _students = students);
  }

  void _showStudentDialog({Student? student}) {
    final nameCtrl = TextEditingController(text: student?.name ?? '');
    final contactCtrl = TextEditingController(text: student?.contact ?? '');
    final timeCtrl = TextEditingController(text: student?.timeSlot ?? '');
    int daysPerWeek = student?.daysPerWeek ?? 1;
    List<String> selectedDays = student != null
        ? student.chosenDays.split(',')
        : [];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 24,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  student == null ? 'Add Student' : 'Edit Student',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Name',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: contactCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Contact (optional)',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: timeCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Time Slot (e.g. 5:00 PM)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Days per week',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<int>(
                  value: daysPerWeek,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                  ),
                  items: [1, 2, 3, 4, 5, 6, 7]
                      .map(
                        (d) => DropdownMenuItem(
                          value: d,
                          child: Text('$d day${d > 1 ? 's' : ''} / week'),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setModalState(() => daysPerWeek = v!),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Chosen Days',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: _allDays.map((day) {
                    final selected = selectedDays.contains(day);
                    return FilterChip(
                      label: Text(day),
                      selected: selected,
                      onSelected: (val) => setModalState(() {
                        if (val)
                          selectedDays.add(day);
                        else
                          selectedDays.remove(day);
                      }),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () async {
                      if (nameCtrl.text.trim().isEmpty) return;
                      final s = Student(
                        id: student?.id,
                        name: nameCtrl.text.trim(),
                        contact: contactCtrl.text.trim(),
                        daysPerWeek: daysPerWeek,
                        chosenDays: selectedDays.join(','),
                        timeSlot: timeCtrl.text.trim(),
                      );
                      if (student == null) {
                        await DBHelper.instance.addStudent(s);
                      } else {
                        await DBHelper.instance.updateStudent(s);
                      }
                      Navigator.pop(context);
                      _loadStudents();
                    },
                    child: Text(
                      student == null ? 'Add Student' : 'Save Changes',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _confirmDelete(Student student) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Student'),
        content: Text(
          'Delete ${student.name}? All attendance records will be removed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              await DBHelper.instance.deleteStudent(student.id!);
              Navigator.pop(context);
              _loadStudents();
            },
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Students'), centerTitle: true),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showStudentDialog(),
        child: const Icon(Icons.add),
      ),
      body: _students.isEmpty
          ? const Center(
              child: Text(
                'No students yet.\nTap + to add one.',
                textAlign: TextAlign.center,
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: _students.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, i) {
                final s = _students[i];
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(child: Text(s.name[0].toUpperCase())),
                    title: Text(
                      s.name,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      '${s.daysPerWeek}x/week • ${s.chosenDays} • ${s.timeSlot}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit),
                          onPressed: () => _showStudentDialog(student: s),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _confirmDelete(s),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
