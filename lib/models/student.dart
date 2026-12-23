class Student {
  final int? id;
  final String name;
  final String contact;
  final int daysPerWeek;
  final String chosenDays; // stored as "Mon,Wed,Fri"
  final String timeSlot;

  Student({
    this.id,
    required this.name,
    required this.contact,
    required this.daysPerWeek,
    required this.chosenDays,
    required this.timeSlot,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'contact': contact,
    'daysPerWeek': daysPerWeek,
    'chosenDays': chosenDays,
    'timeSlot': timeSlot,
  };

  factory Student.fromMap(Map<String, dynamic> map) => Student(
    id: map['id'],
    name: map['name'],
    contact: map['contact'],
    daysPerWeek: map['daysPerWeek'],
    chosenDays: map['chosenDays'],
    timeSlot: map['timeSlot'],
  );
}
