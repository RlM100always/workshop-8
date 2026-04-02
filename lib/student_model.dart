// ============================================================
// student_model.dart
// Data model for Student entity used in SQLite table
// ============================================================

/// Represents a student record stored in the local SQLite database.
class Student {
  final int? id;      // Auto-incremented primary key (nullable for new records)
  final String name;  // Student full name
  final String course; // Course code (e.g., ICT107)
  final String grade; // Letter grade

  Student({
    this.id,
    required this.name,
    required this.course,
    required this.grade,
  });

  /// Convert Student to a Map for SQLite insertion/update.
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id, // Only include id when updating
      'name': name,
      'course': course,
      'grade': grade,
    };
  }

  /// Create a Student from a SQLite row Map.
  factory Student.fromMap(Map<String, dynamic> map) {
    return Student(
      id: map['id'] as int?,
      name: map['name'] as String,
      course: map['course'] as String,
      grade: map['grade'] as String,
    );
  }

  /// Create a Student from a JSON Map (for JSON file import).
  factory Student.fromJson(Map<String, dynamic> json) {
    return Student(
      id: json['id'] as int?,
      name: json['name'] as String,
      course: json['course'] as String,
      grade: json['grade'] as String,
    );
  }

  @override
  String toString() =>
      'Student(id: $id, name: $name, course: $course, grade: $grade)';
}